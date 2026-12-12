#!/usr/bin/env node
// site check <folder> [--headers <file.json>] [--hosts <file.json>]   what the site lacks of what every site must hold
// site publish <folder> [--headers <file.json>]   upload a built site and make it live
// site preview <folder> --host <preview host> [--headers <file.json>]
//                                                  publish a built site as the preview of the pull request the run names (ADR 0002)
// site lighthouse <folder> [--runs <n>] | --warm        the budgets of a site, by Lighthouse CI, one run unless more are asked
// site rollback [<version>]                        go back to the version before, or to the one named
// site versions                                    list the versions in the bucket
// site archive <folder> <file>                     the archive of a built site, the same bytes from the same files
// site status <site-directory>                     send the site's status.toml (or the defaults) to the monitor
//
// An empty value of an option, or an empty version, is the same as none: an action passes its inputs as they are.
//
// The bucket and its credentials come from the environment: SITE_BUCKET,
// R2_ACCOUNT_ID, R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY. The credentials are
// of a token that can read and write that bucket alone.

import { appendFileSync, existsSync, readdirSync, readFileSync, statSync, writeFileSync } from "node:fs";
import { join, relative, sep } from "node:path";

import {
    DeleteObjectsCommand,
    GetObjectCommand,
    ListObjectsV2Command,
    type ListObjectsV2CommandOutput,
    PutObjectCommand,
    S3Client,
} from "@aws-sdk/client-s3";

import { spawnSync } from "../../../shared/core/src/process.ts";
import { archiveOf } from "../src/archive.ts";
import { check } from "../src/check.ts";
import { CURRENT, previewPrefix } from "../src/layout.ts";
import { lighthouseArguments, lighthouseWarmArguments } from "../src/lighthouse.ts";
import { previewRun } from "../src/preview.ts";
import { prefixed, publish, rollback, versions } from "../src/publish.ts";
import { runToken, sendStatus, statusConfiguration } from "../src/status.ts";
import type { SiteFile, Store } from "../src/types.ts";

function need(name: string): string {
    const value = process.env[name];
    if (!value) throw new Error(`${name} is not set`);
    return value;
}

function r2(): Store {
    const Bucket = need("SITE_BUCKET");
    const client = new S3Client({
        region: "auto",
        endpoint: `https://${need("R2_ACCOUNT_ID")}.r2.cloudflarestorage.com`,
        credentials: { accessKeyId: need("R2_ACCESS_KEY_ID"), secretAccessKey: need("R2_SECRET_ACCESS_KEY") },
    });
    return {
        async put(Key, Body, ContentType) {
            await client.send(new PutObjectCommand({ Bucket, Key, Body, ContentType }));
        },
        async get(Key) {
            try {
                const object = await client.send(new GetObjectCommand({ Bucket, Key }));
                return (await object.Body?.transformToString()) ?? null;
            } catch (error) {
                if (error instanceof Error && error.name === "NoSuchKey") return null;
                throw error;
            }
        },
        async list(Prefix) {
            const keys: string[] = [];
            let ContinuationToken: string | undefined;
            do {
                const page: ListObjectsV2CommandOutput = await client.send(new ListObjectsV2Command({ Bucket, Prefix, ContinuationToken }));
                for (const object of page.Contents ?? []) if (object.Key) keys.push(object.Key);
                ContinuationToken = page.IsTruncated ? page.NextContinuationToken : undefined;
            } while (ContinuationToken);
            return keys;
        },
        async remove(keys) {
            for (let at = 0; at < keys.length; at += 1000) {
                const Objects = keys.slice(at, at + 1000).map((Key) => ({ Key }));
                await client.send(new DeleteObjectsCommand({ Bucket, Delete: { Objects, Quiet: true } }));
            }
        },
    };
}

function filesOf(folder: string): SiteFile[] {
    const walk = (dir: string): string[] =>
        readdirSync(dir).flatMap((name) => {
            const path = join(dir, name);
            return statSync(path).isDirectory() ? walk(path) : [path];
        });
    return walk(folder).map((path) => ({ path: relative(folder, path).split(sep).join("/"), read: async () => readFileSync(path) }));
}

// Sortable, and safe as a folder name: 2026-11-30T10-23-20Z.
const now = () =>
    new Date()
        .toISOString()
        .replace(/\.\d+Z$/, "Z")
        .replaceAll(":", "-");

/** The value after a flag, which must be there. */
function valueOf(rest: string[], at: number): string {
    const value = rest[at + 1];
    if (value === undefined) throw new Error(`${rest[at]} needs a file`);
    return value;
}

const [command, ...rest] = process.argv.slice(2);
try {
    if (command === "check" || command === "publish" || command === "preview") {
        const at = rest.indexOf("--headers");
        // An empty file name is no headers: the action passes what its caller gave.
        const headersFile = at === -1 ? "" : valueOf(rest, at);
        const headers = headersFile ? JSON.parse(readFileSync(headersFile, "utf8")) : {};
        const hostsAt = rest.indexOf("--hosts");
        const hostsFile = hostsAt === -1 ? "" : valueOf(rest, hostsAt);
        const hosts = hostsFile ? JSON.parse(readFileSync(hostsFile, "utf8")) : undefined;
        const hostAt = rest.indexOf("--host");
        const folder = rest.find(
            (arg, index) =>
                !arg.startsWith("--") &&
                (at === -1 || index !== at + 1) &&
                (hostsAt === -1 || index !== hostsAt + 1) &&
                (hostAt === -1 || index !== hostAt + 1),
        );
        if (!folder) throw new Error(`${command} needs the folder of the built site`);
        if (command === "check") {
            const faults = await check({ files: filesOf(folder), headers, hosts });
            for (const fault of faults) console.error(fault);
            if (faults.length) throw new Error(`${faults.length} faults: the site is not what every site must be`);
            console.log("the site holds what every site must hold");
        } else if (command === "preview") {
            const host = hostAt === -1 ? "" : valueOf(rest, hostAt);
            if (!/^[a-z0-9.-]+$/.test(host)) throw new Error("preview needs --host, the name the previews are served under");
            const run = previewRun({
                eventName: need("GITHUB_EVENT_NAME"),
                ref: need("GITHUB_REF"),
                repository: need("GITHUB_REPOSITORY"),
                event: JSON.parse(readFileSync(need("GITHUB_EVENT_PATH"), "utf8")),
            });
            if ("skip" in run) {
                console.log(`no preview: ${run.skip}`);
            } else {
                // The built site is read as files and uploaded; nothing of it is run.
                const done = await publish(prefixed(r2(), previewPrefix(run.publish)), { version: now(), files: filesOf(folder), headers });
                const address = `https://pr-${run.publish}.${host}/`;
                console.log(`preview: ${address} (${done.version}; not indexed; refused after the days of the preview host)`);
                if (process.env.GITHUB_STEP_SUMMARY)
                    appendFileSync(process.env.GITHUB_STEP_SUMMARY, `Preview of pull request ${run.publish}: ${address}\n`);
            }
        } else {
            const done = await publish(r2(), { version: now(), files: filesOf(folder), headers });
            console.log(`live: ${done.version}${done.removed.length ? `; removed: ${done.removed.join(", ")}` : ""}`);
        }
    } else if (command === "lighthouse") {
        const at = rest.indexOf("--runs");
        const lhciArgs = rest.includes("--warm") ? lighthouseWarmArguments() : undefined;
        const folder = rest.find((arg, index) => !arg.startsWith("--") && (at === -1 || index !== at + 1));
        if (!folder && !lhciArgs) throw new Error("lighthouse needs the folder of the built site");
        const runs = at === -1 ? 1 : Number(valueOf(rest, at));
        const done = spawnSync("npx", lhciArgs ?? lighthouseArguments(folder as string, runs), { stdio: "inherit" });
        if (done.status !== 0) throw new Error("lighthouse: a budget of the site is not met");
    } else if (command === "rollback") {
        const done = await rollback(r2(), rest[0] || undefined);
        console.log(`live: ${done.to} (was ${done.from})`);
    } else if (command === "versions") {
        const store = r2();
        const live = (JSON.parse((await store.get(CURRENT)) ?? "{}") as { version?: string }).version;
        for (const version of await versions(store)) console.log(version === live ? `${version}  live` : version);
    } else if (command === "archive") {
        const [folder, file] = rest;
        if (!folder || !file) throw new Error("archive needs the folder of the built site and the file to write");
        writeFileSync(file, await new Response(await archiveOf(filesOf(folder))).bytes());
        console.log(file);
    } else if (command === "status") {
        const [directory] = rest;
        if (!directory) throw new Error("status needs the folder that holds the site");
        const file = join(directory, "status.toml");
        const configuration = statusConfiguration(existsSync(file) ? readFileSync(file, "utf8") : null, file);
        const token = await runToken({ url: need("ACTIONS_ID_TOKEN_REQUEST_URL"), token: need("ACTIONS_ID_TOKEN_REQUEST_TOKEN") }, fetch);
        await sendStatus(configuration, token, fetch);
        console.log(`status: sent ${existsSync(file) ? file : "the defaults"}`);
    } else {
        throw new Error(
            "usage: site check <folder> [--headers <file.json>] [--hosts <file.json>] | site lighthouse <folder> [--runs <n>] | site publish <folder> [--headers <file.json>] | site preview <folder> --host <preview host> [--headers <file.json>] | site rollback [<version>] | site versions | site archive <folder> <file> | site status <site-directory>",
        );
    }
} catch (error) {
    console.error(error instanceof Error ? error.message : error);
    process.exit(1);
}

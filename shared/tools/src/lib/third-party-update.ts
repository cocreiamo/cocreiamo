// The snapshots of third_party/ are refreshed from their forks (requirement
// thirdPartySnapshotsAreRefreshedFromUpstream). The forks and their refs are one list, `thirdParty` of
// shared/facts/third-party.cue, from which copy.bara.sky is generated; this module checks that every
// METADATA.toml names the same fork and ref, and refreshes a snapshot: Copybara writes the fork at its ref
// into a folder, the folder replaces the snapshot, and the commits, the distance to upstream and the date
// of METADATA.toml are written again.
import {
    cpSync,
    existsSync,
    mkdtempSync,
    readdirSync,
    readFileSync,
    rmSync,
    statSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { parseTomlText } from "../../../core/src/index.ts";
import type { RunsACommand } from "../../../core/src/process.ts";
import { copybaraJar, migrateArguments } from "./mirror.ts";

export interface Snapshot {
    readonly ref: string;
    readonly refresh: boolean;
}
export type Snapshots = Readonly<Record<string, Snapshot>>;

/** What METADATA.toml says of the fork of a snapshot. */
export interface Metadata {
    readonly fork?: string;
    readonly fork_ref?: string;
}

/** The address of the fork of a snapshot: it has the name of its upstream (decision 2026-12-09-a-fork-keeps-the-name-of-its-upstream). */
export const forkOf = (organization: string, name: string): string =>
    `https://github.com/${organization}/${name}`;

/** The faults between the list of the snapshots and the folders of third_party/ with their METADATA.toml (`undefined` for a folder with none). */
export function metadataFaults(
    snapshots: Snapshots,
    organization: string,
    metadata: ReadonlyMap<string, Metadata | undefined>,
): string[] {
    const faults: string[] = [];
    for (const [name, found] of [...metadata].toSorted(([a], [b]) =>
        a.localeCompare(b),
    )) {
        const snapshot = snapshots[name];
        if (found === undefined)
            faults.push(`third_party/${name} has no METADATA.toml`);
        if (snapshot === undefined) {
            faults.push(
                `third_party/${name} has no entry in shared/facts/third-party.cue`,
            );
            continue;
        }
        if (found === undefined || !snapshot.refresh) continue;
        const fork = forkOf(organization, name);
        if (found.fork !== fork || found.fork_ref !== snapshot.ref)
            faults.push(
                `shared/facts/third-party.cue names ${fork} at ${snapshot.ref} for ${name}, METADATA.toml says ${found.fork ?? "nothing"} at ${found.fork_ref ?? "nothing"}`,
            );
    }
    for (const name of Object.keys(snapshots).toSorted())
        if (!metadata.has(name))
            faults.push(
                `shared/facts/third-party.cue names ${name}, which has no folder in third_party/`,
            );
    return faults;
}

/** The snapshots that have no workflow in the text of copy.bara.sky (or, with no refresh, have one). */
export function workflowFaults(snapshots: Snapshots, sky: string): string[] {
    return Object.entries(snapshots)
        .toSorted(([a], [b]) => a.localeCompare(b))
        .flatMap(([name, snapshot]) => {
            const has = sky.includes(`\nthird_party("${name}", `);
            if (snapshot.refresh && !has)
                return [`copy.bara.sky has no workflow for ${name}`];
            if (!snapshot.refresh && has)
                return [
                    `copy.bara.sky has a workflow for ${name}, which is not refreshed`,
                ];
            return [];
        });
}

export interface Refreshed {
    readonly upstreamCommit: string;
    readonly forkCommit: string;
    readonly ahead: number;
    readonly behind: number;
    readonly today: string;
}

/** METADATA.toml with the values of this refresh; every comment and every other field stays. */
export function rewriteMetadata(text: string, values: Refreshed): string {
    let result = text;
    for (const [key, value] of [
        ["upstream_commit", `"${values.upstreamCommit}"`],
        ["fork_commit", `"${values.forkCommit}"`],
        ["ahead_by", String(values.ahead)],
        ["behind_by", String(values.behind)],
        ["imported", `"${values.today}"`],
    ] as const) {
        const field = new RegExp(`^(${key} = )[^#\\n]*?(\\s*(#.*)?)$`, "m");
        if (!field.test(result))
            throw new Error(`METADATA.toml has no field ${key}`);
        result = result.replace(
            field,
            (_, head: string, tail: string) => `${head}${value}${tail}`,
        );
    }
    return result;
}

const stringOf = (value: unknown): string =>
    typeof value === "string" ? value : "";

function read(runner: RunsACommand, program: string, args: string[]): string {
    const result = runner.run(program, args);
    if (result.status !== 0)
        throw new Error(
            `${[program, ...args].join(" ")} failed: ${result.stderr.trim()}`,
        );
    return result.stdout;
}

/** The commit a ref of a repository is at. */
export function headOf(runner: RunsACommand, url: string, ref: string): string {
    const first = read(runner, "git", [
        "ls-remote",
        url,
        ref,
        `refs/heads/${ref}`,
        `refs/tags/${ref}`,
    ])
        .split("\n")[0]
        ?.split(/\s+/)[0];
    if (first === undefined || first === "")
        throw new Error(`${url} has no ref ${ref}`);
    return first;
}

/** (ahead, behind) of the fork over its upstream, read from the platform. */
export function distance(
    runner: RunsACommand,
    upstream: string,
    upstreamRef: string,
    fork: string,
    forkRef: string,
): [number, number] {
    const repository = upstream
        .replace("https://github.com/", "")
        .split("/")
        .slice(0, 2)
        .join("/");
    const owner = fork.replace("https://github.com/", "").split("/")[0];
    const counts: unknown = JSON.parse(
        read(runner, "gh", [
            "api",
            `repos/${repository}/compare/${upstreamRef}...${owner}:${forkRef}`,
            "--jq",
            "[.ahead_by,.behind_by]",
        ]),
    );
    if (!Array.isArray(counts) || counts.length !== 2)
        throw new Error("the comparison has no counts");
    return [Number(counts[0]), Number(counts[1])];
}

/** Replaces everything in the snapshot but METADATA.toml with what Copybara wrote in `from`. */
export function replaceSnapshot(target: string, from: string): void {
    for (const child of readdirSync(target))
        if (child !== "METADATA.toml")
            rmSync(join(target, child), { recursive: true, force: true });
    for (const child of readdirSync(from))
        if (child !== "METADATA.toml")
            cpSync(join(from, child), join(target, child), {
                recursive: true,
                verbatimSymlinks: true,
            });
}

export interface RefreshContext {
    readonly runner: RunsACommand;
    readonly root: string;
    readonly snapshots: Snapshots;
    readonly today: string;
    /** The path of the jar of Copybara. */
    readonly jar?: string;
}

/** Refreshes `third_party/<name>/`; it changes files only, the pull request is the caller's. */
export function refresh(context: RefreshContext, name: string): void {
    const snapshot = context.snapshots[name];
    if (snapshot === undefined)
        throw new Error(
            `no snapshot named ${name} in shared/facts/third-party.cue`,
        );
    if (!snapshot.refresh)
        throw new Error(
            `${name} is not refreshed: its fork no longer exists (shared/facts/third-party.cue)`,
        );
    const target = join(context.root, "third_party", name);
    const path = join(target, "METADATA.toml");
    const text = readFileSync(path, "utf8");
    const meta = parseTomlText(path, text) as Record<string, unknown>;
    const fork = stringOf(meta["fork"]);
    const upstream = stringOf(meta["upstream"]);
    const out = mkdtempSync(join(tmpdir(), "snapshot-"));
    try {
        // --force: each run is a whole snapshot, with no record of an earlier one.
        read(context.runner, "java", [
            "-jar",
            context.jar ?? copybaraJar(),
            "migrate",
            ...migrateArguments(context.root, `third-party-${name}`, {
                force: true,
            }),
            "--folder-dir",
            out,
        ]);
        replaceSnapshot(target, out);
    } finally {
        rmSync(out, { recursive: true, force: true });
    }
    const upstreamRef = stringOf(meta["upstream_ref"]);
    const [ahead, behind] = distance(
        context.runner,
        upstream,
        upstreamRef,
        fork,
        snapshot.ref,
    );
    writeFileSync(
        path,
        rewriteMetadata(text, {
            upstreamCommit: headOf(context.runner, upstream, upstreamRef),
            forkCommit: headOf(context.runner, fork, snapshot.ref),
            ahead,
            behind,
            today: context.today,
        }),
    );
}

/** The METADATA.toml of every folder of third_party/ (`undefined` for a folder with none). */
export function readMetadata(root: string): Map<string, Metadata | undefined> {
    const directory = join(root, "third_party");
    const found = new Map<string, Metadata | undefined>();
    for (const name of readdirSync(directory)) {
        if (!statSync(join(directory, name)).isDirectory()) continue;
        const path = join(directory, name, "METADATA.toml");
        if (!existsSync(path)) {
            found.set(name, undefined);
            continue;
        }
        const meta = parseTomlText(path, readFileSync(path, "utf8")) as Record<
            string,
            unknown
        >;
        found.set(name, {
            fork: stringOf(meta["fork"]),
            fork_ref: stringOf(meta["fork_ref"]),
        });
    }
    return found;
}

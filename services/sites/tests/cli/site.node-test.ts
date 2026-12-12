// The command that publishes a site, run as a process against a stand-in of the bucket's interface
// (s3-stand-in.ts): the real S3 client is never given a socket.

import assert from "node:assert/strict";
import { commandRunner } from "../../../../shared/core/src/process.ts";
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { after, before, describe, test } from "node:test";
import { fileURLToPath } from "node:url";

const HERE = dirname(fileURLToPath(import.meta.url));
const SITE = join(HERE, "..", "..", "bin", "site.ts");
const STAND_IN = join(HERE, "s3-stand-in.ts");

let work: string;
before(() => {
    work = mkdtempSync(join(tmpdir(), "site-cli-"));
});
after(() => rmSync(work, { recursive: true, force: true }));

interface Bucket {
    file: string;
    calls: string;
    dir: string;
}

/** One bucket: the file it is kept in and the log of what was asked of it. */
function bucket(name: string): Bucket {
    const dir = join(work, name);
    mkdirSync(dir);
    return { file: join(dir, "bucket.json"), calls: join(dir, "calls.jsonl"), dir };
}

/** The built site `pages` ({path: text}) in a folder of its own. */
function built(where: string, pages: Record<string, string>): string {
    const folder = join(where, "site");
    for (const [path, text] of Object.entries(pages)) {
        mkdirSync(join(folder, dirname(path)), { recursive: true });
        writeFileSync(join(folder, path), text);
    }
    return folder;
}

function site(
    store: Bucket,
    args: string[],
    { now = "2026-12-01T10:00:00Z", page = "1000", env = {} }: { now?: string; page?: string; env?: Record<string, string> } = {},
) {
    return commandRunner.run(process.execPath, ["--import", STAND_IN, SITE, ...args], {
        env: {
            ...(process.env["PATH"] === undefined ? {} : { PATH: process.env["PATH"] }),
            SITE_BUCKET: "site-bucket",
            R2_ACCOUNT_ID: "account",
            R2_ACCESS_KEY_ID: "key",
            R2_SECRET_ACCESS_KEY: "secret",
            FAKE_S3_FILE: store.file,
            FAKE_S3_CALLS: store.calls,
            FAKE_S3_PAGE: page,
            FAKE_NOW: now,
            ...env,
        },
    });
}

/** The arguments of publish or check with a headers file: the same arguments with a headers file. */
function withHeaders(store: Bucket, command: string, folder: string, headers = {}): string[] {
    const file = join(store.dir, "headers.json");
    writeFileSync(file, JSON.stringify(headers));
    return [command, folder, "--headers", file];
}

const objects = (store: Bucket): Record<string, string> => JSON.parse(readFileSync(store.file, "utf8"));
const deletes = (store: Bucket) =>
    readFileSync(store.calls, "utf8")
        .trim()
        .split("\n")
        .map((line) => JSON.parse(line) as { deleted?: number })
        .filter((call) => "deleted" in call)
        .map((call) => call.deleted);
const minute = (n: number) => `2026-12-01T10:0${n}:00Z`;

// A site that holds what every site must hold.
const PAGES = { "index.html": '<!doctype html><html lang="en"><title>t</title>home', "404.html": "lost", "assets/site.css": "css" };

describe("publish", () => {
    test("a built site is uploaded under a version named by the clock and made live last", () => {
        const store = bucket("publish");
        const done = site(store, withHeaders(store, "publish", built(store.dir, PAGES)));
        assert.equal(done.status, 0, done.stderr);
        assert.match(done.stdout, /live: 2026-12-01T10-00-00Z/);
        const kept = objects(store);
        for (const path of Object.keys(PAGES)) assert.ok(`versions/2026-12-01T10-00-00Z/${path}` in kept, path);
        assert.ok("versions/2026-12-01T10-00-00Z/_site.json" in kept);
        assert.equal((JSON.parse(kept["current.json"] as string) as { version: string }).version, "2026-12-01T10-00-00Z");
    });

    test("the headers file is read and kept with the version", () => {
        const store = bucket("headers");
        const headers = join(store.dir, "headers.json");
        writeFileSync(headers, JSON.stringify({ "X-Site": "one" }));
        const done = site(store, ["publish", built(store.dir, PAGES), "--headers", headers]);
        assert.equal(done.status, 0, done.stderr);
        assert.deepEqual((JSON.parse(objects(store)["current.json"] as string) as { headers: unknown }).headers, { "X-Site": "one" });
    });

    test("a folder with no index.html changes nothing in the bucket", () => {
        const store = bucket("no-index");
        const done = site(store, withHeaders(store, "publish", built(store.dir, { "about.html": "x" })));
        assert.equal(done.status, 1);
        assert.match(done.stderr, /no index\.html/);
        assert.equal(existsSync(store.file), false, "nothing was written");
    });

    test("without a folder it fails and says what it needs", () => {
        const done = site(bucket("no-folder"), ["publish"]);
        assert.equal(done.status, 1);
        assert.match(done.stderr, /needs the folder of the built site/);
    });

    test("only the newest five versions are kept, and the delete goes in batches of a thousand", () => {
        const store = bucket("prune");
        // The first version holds 1200 files: removing it takes two deletes.
        const big = Object.fromEntries(Array.from({ length: 1200 }, (_, n) => [`p/${n}.txt`, "x"]));
        site(store, withHeaders(store, "publish", built(store.dir, { ...PAGES, ...big })), { now: minute(0) });
        for (let n = 1; n <= 5; n++) {
            rmSync(join(store.dir, "site"), { recursive: true });
            const done = site(store, withHeaders(store, "publish", built(store.dir, PAGES)), { now: minute(n) });
            assert.equal(done.status, 0, done.stderr);
        }
        const versions = [
            ...new Set(
                Object.keys(objects(store))
                    .filter((k) => k.startsWith("versions/"))
                    .map((k) => k.split("/")[1]),
            ),
        ];
        assert.deepEqual(
            versions.toSorted(),
            [1, 2, 3, 4, 5].map((n) => minute(n).replaceAll(":", "-")),
        );
        assert.deepEqual(deletes(store), [1000, 204]);
    });
});

describe("the folder argument", () => {
    test("publish finds its folder when no headers file is given", () => {
        const store = bucket("no-headers-publish");
        const done = site(store, ["publish", built(store.dir, PAGES)]);
        assert.equal(done.status, 0, done.stderr);
    });

    test("check finds its folder when no headers file is given", () => {
        const store = bucket("no-headers-check");
        const done = site(store, ["check", built(store.dir, PAGES)]);
        assert.doesNotMatch(done.stderr, /needs the folder/);
    });

    test("an empty headers or hosts file, as an action passes an empty input, is the same as none", () => {
        const store = bucket("empty-options");
        const folder = built(store.dir, PAGES);
        const published = site(store, ["publish", folder, "--headers", ""]);
        assert.equal(published.status, 0, published.stderr);
        const checked = site(store, ["check", folder, "--headers", "", "--hosts", ""]);
        assert.doesNotMatch(checked.stderr, /needs the folder|ENOENT/);
    });
});

describe("versions and rollback", () => {
    test("every version is listed across the pages of the listing, with the live one marked", () => {
        const store = bucket("versions");
        for (let n = 0; n < 3; n++) {
            rmSync(join(store.dir, "site"), { recursive: true, force: true });
            assert.equal(site(store, withHeaders(store, "publish", built(store.dir, PAGES)), { now: minute(n), page: "2" }).status, 0);
        }
        const listed = site(store, ["versions"], { page: "2" });
        assert.equal(listed.status, 0, listed.stderr);
        assert.deepEqual(listed.stdout.trim().split("\n"), ["2026-12-01T10-00-00Z", "2026-12-01T10-01-00Z", "2026-12-01T10-02-00Z  live"]);
    });

    test("a rollback goes to the version before, or to the one named", () => {
        const store = bucket("rollback");
        for (let n = 0; n < 3; n++) {
            rmSync(join(store.dir, "site"), { recursive: true, force: true });
            site(store, withHeaders(store, "publish", built(store.dir, PAGES)), { now: minute(n) });
        }
        const back = site(store, ["rollback"]);
        assert.equal(back.status, 0, back.stderr);
        assert.match(back.stdout, /live: 2026-12-01T10-01-00Z \(was 2026-12-01T10-02-00Z\)/);
        const empty = site(store, ["rollback", ""]);
        assert.match(empty.stdout, /live: 2026-12-01T10-00-00Z \(was 2026-12-01T10-01-00Z\)/, "an empty version is the one before");
        const named = site(store, ["rollback", "2026-12-01T10-00-00Z"]);
        assert.match(named.stdout, /live: 2026-12-01T10-00-00Z/);
        assert.equal((JSON.parse(objects(store)["current.json"] as string) as { version: string }).version, "2026-12-01T10-00-00Z");
    });

    test("a rollback with nothing before it, or to a version not in the bucket, fails and moves nothing", () => {
        const store = bucket("rollback-fails");
        site(store, withHeaders(store, "publish", built(store.dir, PAGES)));
        const unchanged = readFileSync(store.file, "utf8");
        assert.match(site(store, ["rollback"]).stderr, /no earlier version/);
        assert.match(site(store, ["rollback", "nope"]).stderr, /not in the bucket/);
        assert.equal(readFileSync(store.file, "utf8"), unchanged);
    });

    test("a bucket that holds no pointer is an empty list, not an error", () => {
        const store = bucket("empty");
        writeFileSync(store.file, "{}");
        const listed = site(store, ["versions"]);
        assert.equal(listed.status, 0, listed.stderr);
        assert.equal(listed.stdout, "");
    });
});

describe("the command", () => {
    test("a command it does not know prints the usage and fails", () => {
        const done = site(bucket("usage"), ["frobnicate"]);
        assert.equal(done.status, 1);
        assert.match(done.stderr, /usage: site check/);
    });

    for (const name of ["SITE_BUCKET", "R2_ACCOUNT_ID", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY"]) {
        test(`${name} unset stops a command that needs the bucket before it asks for anything`, () => {
            const store = bucket(`need-${name}`);
            const done = site(store, ["versions"], { env: { [name]: "" } });
            assert.equal(done.status, 1);
            assert.match(done.stderr, new RegExp(`${name} is not set`));
        });
    }

    test("a check needs no credential and fails on a site that lacks what every site must hold", () => {
        const store = bucket("check");
        const done = site(
            store,
            withHeaders(store, "check", built(store.dir, { "index.html": "<script src=https://cdn.example/x.js></script>" })),
            {
                env: { SITE_BUCKET: "", R2_ACCOUNT_ID: "" },
            },
        );
        assert.equal(done.status, 1);
        assert.match(done.stderr, /faults/);
    });
});

const text = (file: string) => readFileSync(join(HERE, "..", "..", file), "utf8");

describe("the actions that call the command", () => {
    const actions = ["action.yml", "archive/action.yml", "check/action.yml", "rollback/action.yml", "status/action.yml"];

    for (const file of actions) {
        test(`${file} installs no development package and calls only commands the command knows`, () => {
            const yaml = text(file);
            assert.match(yaml, /npm ci --omit=dev/);
            const called = [...yaml.matchAll(/(?:site\.ts|\$site)"? (\w+)/g)].map((match) => match[1] as string);
            assert.ok(called.length > 0);
            for (const command of called)
                assert.ok(["archive", "check", "publish", "rollback", "status", "versions"].includes(command), command);
        });
    }

    test("every step of an action is one line that calls one command, never a script", () => {
        for (const file of actions) {
            const yaml = text(file);
            assert.doesNotMatch(yaml, /run: [|>]/, file);
            for (const [, line] of yaml.matchAll(/run: (.*)/g))
                assert.doesNotMatch(line ?? "", /;|&&|\|\||\bif\b|python|curl|tar /, `${file}: ${line}`);
        }
    });
});

describe("preview", () => {
    /** The event of a run started by the end of a build of pull request `number` of this repository. */
    function event(store: Bucket, number: unknown, head = "cocreiamo/cocreiamo"): string {
        const file = join(store.dir, "event.json");
        writeFileSync(
            file,
            JSON.stringify({
                repository: { full_name: "cocreiamo/cocreiamo", default_branch: "main" },
                workflow_run: {
                    conclusion: "success",
                    event: "pull_request",
                    head_repository: { full_name: head },
                    pull_requests: [{ number }],
                },
            }),
        );
        return file;
    }
    const github = (file: string, ref = "refs/heads/main") => ({
        GITHUB_EVENT_NAME: "workflow_run",
        GITHUB_REF: ref,
        GITHUB_REPOSITORY: "cocreiamo/cocreiamo",
        GITHUB_EVENT_PATH: file,
    });
    const args = (folder: string) => ["preview", folder, "--host", "preview.example.com", "--headers", ""];

    test("the preview of the pull request the event names is published under its prefix alone", () => {
        const store = bucket("preview");
        const done = site(store, args(built(store.dir, PAGES)), { env: github(event(store, 12)) });
        assert.equal(done.status, 0, done.stderr);
        assert.match(done.stdout, /https:\/\/pr-12\.preview\.example\.com\//);
        const keys = Object.keys(objects(store));
        assert.ok(keys.length > 0 && keys.every((key) => key.startsWith("pr-12/")), keys.join(", "));
        assert.equal((JSON.parse(objects(store)["pr-12/current.json"] as string) as { version: string }).version, "2026-12-01T10-00-00Z");
    });

    test("a run off the default branch, or a number that is not plain, writes nothing", () => {
        const store = bucket("preview-refused");
        const folder = built(store.dir, PAGES);
        for (const env of [github(event(store, 12), "refs/heads/feature"), github(event(store, "12/../x"))]) {
            const done = site(store, args(folder), { env });
            assert.equal(done.status, 1);
            assert.match(done.stderr, /no preview is published/);
        }
        assert.equal(existsSync(store.file), false, "nothing was written");
    });

    test("a fork gets no preview, and the run says so without failing", () => {
        const store = bucket("preview-fork");
        const done = site(store, args(built(store.dir, PAGES)), { env: github(event(store, 12, "someone/fork")) });
        assert.equal(done.status, 0, done.stderr);
        assert.match(done.stdout, /no preview: the pull request comes from another repository/);
        assert.equal(existsSync(store.file), false);
    });
});

// The command that publishes a site, run as a process against a stand-in of the bucket's interface
// (s3-stand-in.mjs): the real S3 client is never given a socket.

import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { after, before, describe, test } from "node:test";
import { fileURLToPath } from "node:url";

const HERE = dirname(fileURLToPath(import.meta.url));
const SITE = join(HERE, "..", "..", "bin", "site.mjs");
const STAND_IN = join(HERE, "s3-stand-in.mjs");

let work;
before(() => {
    work = mkdtempSync(join(tmpdir(), "site-cli-"));
});
after(() => rmSync(work, { recursive: true, force: true }));

/** One bucket: the file it is kept in and the log of what was asked of it. */
function bucket(name) {
    const dir = join(work, name);
    mkdirSync(dir);
    return { file: join(dir, "bucket.json"), calls: join(dir, "calls.jsonl"), dir };
}

/** The built site `pages` ({path: text}) in a folder of its own. */
function built(where, pages) {
    const folder = join(where, "site");
    for (const [path, text] of Object.entries(pages)) {
        mkdirSync(join(folder, dirname(path)), { recursive: true });
        writeFileSync(join(folder, path), text);
    }
    return folder;
}

function site(store, args, { now = "2026-12-01T10:00:00Z", page = "1000", env = {} } = {}) {
    return spawnSync(process.execPath, ["--import", STAND_IN, SITE, ...args], {
        encoding: "utf8",
        env: {
            PATH: process.env.PATH,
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
function withHeaders(store, command, folder, headers = {}) {
    const file = join(store.dir, "headers.json");
    writeFileSync(file, JSON.stringify(headers));
    return [command, folder, "--headers", file];
}

const objects = (store) => JSON.parse(readFileSync(store.file, "utf8"));
const deletes = (store) =>
    readFileSync(store.calls, "utf8")
        .trim()
        .split("\n")
        .map((line) => JSON.parse(line))
        .filter((call) => "deleted" in call)
        .map((call) => call.deleted);
const minute = (n) => `2026-12-01T10:0${n}:00Z`;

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
        assert.equal(JSON.parse(kept["current.json"]).version, "2026-12-01T10-00-00Z");
    });

    test("the headers file is read and kept with the version", () => {
        const store = bucket("headers");
        const headers = join(store.dir, "headers.json");
        writeFileSync(headers, JSON.stringify({ "X-Site": "one" }));
        const done = site(store, ["publish", built(store.dir, PAGES), "--headers", headers]);
        assert.equal(done.status, 0, done.stderr);
        assert.deepEqual(JSON.parse(objects(store)["current.json"]).headers, { "X-Site": "one" });
    });

    test("a folder with no index.html changes nothing in the bucket", () => {
        const store = bucket("no-index");
        const done = site(store, withHeaders(store, "publish", built(store.dir, { "about.html": "x" })));
        assert.equal(done.status, 1);
        assert.match(done.stderr, /no index\.html/);
        assert.equal(existsSync(store.file), false, "nothing was written");
    });

    test("a prefix keeps everything of a preview under it and leaves the rest of the bucket alone", () => {
        const store = bucket("prefix");
        writeFileSync(store.file, JSON.stringify({ "current.json": '{"version":"live"}' }));
        const done = site(store, ["publish", built(store.dir, PAGES), "--prefix", "pr-12/"]);
        assert.equal(done.status, 0, done.stderr);
        const kept = objects(store);
        assert.equal(kept["current.json"], '{"version":"live"}');
        assert.equal(JSON.parse(kept["pr-12/current.json"]).version, "2026-12-01T10-00-00Z");
        assert.ok("pr-12/versions/2026-12-01T10-00-00Z/index.html" in kept);
    });

    test("a prefix that is not a pull request is refused and nothing is written", () => {
        const store = bucket("bad-prefix");
        const folder = built(store.dir, PAGES);
        for (const prefix of ["", "versions/", "pr-0/", "pr-1", "../x/"]) {
            const done = site(store, ["publish", folder, "--prefix", prefix]);
            assert.equal(done.status, 1, prefix);
            assert.match(done.stderr, /--prefix must be pr-<number>\//, prefix);
        }
        assert.equal(existsSync(store.file), false);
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
            versions.sort(),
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
        const named = site(store, ["rollback", "2026-12-01T10-00-00Z"]);
        assert.match(named.stdout, /live: 2026-12-01T10-00-00Z/);
        assert.equal(JSON.parse(objects(store)["current.json"]).version, "2026-12-01T10-00-00Z");
    });

    test("a rollback with nothing before it, or to a version not in the bucket, fails and moves nothing", () => {
        const store = bucket("rollback-fails");
        site(store, withHeaders(store, "publish", built(store.dir, PAGES)));
        const before = readFileSync(store.file, "utf8");
        assert.match(site(store, ["rollback"]).stderr, /no earlier version/);
        assert.match(site(store, ["rollback", "nope"]).stderr, /not in the bucket/);
        assert.equal(readFileSync(store.file, "utf8"), before);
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

describe("the actions that call the command", () => {
    const actions = ["action.yml", "check/action.yml", "rollback/action.yml"];
    const text = (file) => readFileSync(join(HERE, "..", "..", file), "utf8");

    for (const file of actions) {
        test(`${file} installs no development package and calls only commands the command knows`, () => {
            const yaml = text(file);
            assert.match(yaml, /npm ci --omit=dev/);
            const called = [...yaml.matchAll(/(?:site\.mjs|\$site)"? (\w+)/g)].map((match) => match[1]);
            assert.ok(called.length > 0);
            for (const command of called) assert.ok(["check", "publish", "rollback", "versions"].includes(command), command);
        });
    }

    test("every action passes the headers file only when one was given", () => {
        for (const file of ["action.yml", "check/action.yml"]) assert.match(text(file), /if \[ -n "\$HEADERS" \]/);
    });
});

describe("the workflows of a preview", () => {
    const folder = join(HERE, "..", "..", "..", "..", ".github", "workflows");
    const files = () => readdirSync(folder).filter((name) => name.endsWith(".yml"));
    const text = (name) => readFileSync(join(folder, name), "utf8");

    // The faults of a set of workflows (name to text): who reads the preview token, and how.
    function previewFaults(workflows) {
        const faults = [];
        const startedByWorkflowRun = (yaml) => /^on:\s*\n\s+workflow_run:/m.test(yaml) && !/^\s+pull_request(_target)?:/m.test(yaml);
        for (const [name, yaml] of Object.entries(workflows)) {
            if (!/secrets\.PREVIEW_R2_/.test(yaml)) continue;
            if (!/^on:\s*\n\s+workflow_call:/m.test(yaml)) faults.push(`${name}: reads the preview token and is not reusable`);
            for (const block of yaml.split(/uses: actions\/checkout@/).slice(1))
                if (!/with:[\s\S]*?repository: cocreiamo\/cocreiamo/.test(block.split(/\n\s+- /)[0]))
                    faults.push(`${name}: checks out the repository of the pull request`);
            if (!yaml.includes("^[1-9][0-9]{0,8}$")) faults.push(`${name}: does not validate the number of the pull request`);
            if (/github\.event\.pull_request\./.test(yaml))
                faults.push(`${name}: reads the pull request instead of the event of the build`);
            for (const [caller, other] of Object.entries(workflows))
                if (other.includes(`workflows/${name}`) && !startedByWorkflowRun(other))
                    faults.push(`${caller}: calls ${name} without being started by workflow_run alone`);
        }
        return faults;
    }

    test("test_a_preview_is_published_by_the_default_branch", () => {
        const all = Object.fromEntries(files().map((name) => [name, text(name)]));
        assert.ok(Object.values(all).some((yaml) => /secrets\.PREVIEW_R2_/.test(yaml)));
        assert.deepEqual(previewFaults(all), []);
    });

    test("test_a_preview_is_published_by_the_default_branch_detects_violation", () => {
        const publisher =
            "on:\n  workflow_call:\njobs:\n  a:\n    steps:\n      - uses: actions/checkout@x\n        with:\n          repository: cocreiamo/cocreiamo\n      - run: '[[ \"$N\" =~ ^[1-9][0-9]{0,8}$ ]]'\n        env:\n          K: ${{ secrets.PREVIEW_R2_KEY }}\n";
        const caller = (trigger) => `on:\n  ${trigger}:\njobs:\n  a:\n    uses: ./.github/workflows/p.yml\n`;
        assert.deepEqual(previewFaults({ "p.yml": publisher, "c.yml": caller("workflow_run") }), []);
        assert.equal(previewFaults({ "p.yml": publisher, "c.yml": caller("pull_request") }).length, 1);
        assert.equal(
            previewFaults({ "p.yml": publisher.replace("repository: cocreiamo/cocreiamo", "ref: x"), "c.yml": caller("workflow_run") })
                .length,
            1,
        );
        assert.equal(previewFaults({ "p.yml": publisher.replace("[1-9][0-9]{0,8}", "x"), "c.yml": caller("workflow_run") }).length, 1);
    });
});

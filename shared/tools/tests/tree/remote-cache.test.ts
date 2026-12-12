// aPullRequestNeverWritesTheBuildCache: the root .bazelrc uploads only in the writing configuration,
// a run takes that configuration only for a push to the default branch, and every job of the
// reusable check takes its configuration before its task runs.
import { readFileSync } from "node:fs";
import { join } from "node:path";

import { expect, test } from "vitest";

import { verifies } from "../../../core/src/testing.ts";
import {
    bazelrcLines,
    configOptions,
    expiryOf,
    helperAnswer,
    helperAnswerOrNone,
    REMOTE_CACHE,
    remoteCacheConfig,
    uploadFaults,
} from "../../src/lib/bazel-remote-cache.ts";
import { MONOREPO } from "../helpers/model.ts";

const RUNS = [
    { GITHUB_EVENT_NAME: "pull_request", GITHUB_REF: "refs/pull/1/merge" },
    { GITHUB_EVENT_NAME: "pull_request_target", GITHUB_REF: "refs/heads/main" },
    {
        GITHUB_EVENT_NAME: "merge_group",
        GITHUB_REF: "refs/heads/gh-readonly-queue/main/pr-1-0",
    },
    { GITHUB_EVENT_NAME: "workflow_dispatch", GITHUB_REF: "refs/heads/main" },
    { GITHUB_EVENT_NAME: "push", GITHUB_REF: "refs/heads/feature" },
    { GITHUB_EVENT_NAME: "push", GITHUB_REF: "refs/tags/v1" },
    { GITHUB_EVENT_NAME: "schedule", GITHUB_REF: "refs/heads/main" },
];
const WRITER = { GITHUB_EVENT_NAME: "push", GITHUB_REF: "refs/heads/main" };

function wiringFaults(checkYml: string): string[] {
    const choice = checkYml.indexOf("run: mise run //:ci:setup-remote-cache\n");
    const task = checkYml.indexOf("run: mise run //:ci:run\n");
    const faults: string[] = [];
    if (choice < 0)
        faults.push(
            "check.yml: no step takes the configuration of the remote cache",
        );
    else if (task < 0 || choice > task)
        faults.push(
            "check.yml: the configuration of the remote cache is taken after the task",
        );
    return faults;
}

verifies(
    "aPullRequestNeverWritesTheBuildCache",
    () => {
        expect(
            uploadFaults(readFileSync(join(MONOREPO, ".bazelrc"), "utf8")),
        ).toEqual([]);
        for (const run of RUNS)
            expect(remoteCacheConfig(run), JSON.stringify(run)).toBe(
                REMOTE_CACHE.read,
            );
        expect(remoteCacheConfig(WRITER)).toBe(REMOTE_CACHE.write);
        const rc = readFileSync(join(MONOREPO, ".bazelrc"), "utf8");
        // Written out, so a run that queries an older revision, whose .bazelrc lacks the configuration, still starts.
        for (const run of RUNS) {
            const lines = bazelrcLines(rc, run);
            expect(lines).not.toMatch(
                /--config=|--credential_helper=|_results=true/,
            );
            expect(lines).toContain(
                "common --remote_upload_local_results=false\n",
            );
        }
        const written = bazelrcLines(rc, WRITER);
        expect(written).not.toMatch(/--config=/);
        expect(
            written.lastIndexOf("--remote_upload_local_results=true"),
        ).toBeGreaterThan(
            written.lastIndexOf("--remote_upload_local_results=false"),
        );
        expect(() => configOptions("common:a --config=a\n", "a")).toThrow(
            /itself/,
        );
        expect(() => configOptions(rc, "absent")).toThrow(/no option/);
        expect(
            wiringFaults(
                readFileSync(
                    join(MONOREPO, ".github/workflows/check.yml"),
                    "utf8",
                ),
            ),
        ).toEqual([]);
    },
    () => {
        const rc = readFileSync(join(MONOREPO, ".bazelrc"), "utf8");
        // The upload turned on for every run, or the reading configuration that forgets to turn it off.
        expect(
            uploadFaults(`${rc}\ncommon --remote_upload_local_results=true\n`),
        ).toEqual([
            "every run: --remote_upload_local_results=true uploads outside remote-cache-write",
        ]);
        expect(
            uploadFaults(
                rc.replace(
                    "common:remote-cache --remote_upload_local_results=false\n",
                    "",
                ),
            ),
        ).toEqual([
            "remote-cache: does not set --remote_upload_local_results=false",
        ]);
        expect(
            uploadFaults(
                `${rc}\nbuild --remote_cache=https://cache-credentials.cocreiamo.com\n`,
            ),
        ).toEqual([
            "every run: --remote_cache=https://cache-credentials.cocreiamo.com is outside remote-cache and remote-cache-write",
        ]);
        expect(
            uploadFaults(
                `${rc}\ncommon:remote-cache --remote_upload_local_results\n`,
            ),
        ).toEqual([
            "remote-cache: --remote_upload_local_results uploads outside remote-cache-write",
        ]);
        const check = readFileSync(
            join(MONOREPO, ".github/workflows/check.yml"),
            "utf8",
        );
        expect(
            wiringFaults(
                check.replace(
                    "mise run //:ci:setup-remote-cache",
                    "mise run //:ci:other",
                ),
            ),
        ).toEqual([
            "check.yml: no step takes the configuration of the remote cache",
        ]);
    },
);

function tokenWith(claims: object): string {
    return [
        "e30",
        Buffer.from(JSON.stringify(claims)).toString("base64url"),
        "c2ln",
    ].join(".");
}

test("the credential helper presents the job's token for the cache, and nothing without one", async () => {
    const asked: [string, string][] = [];
    const token = tokenWith({ exp: 1_800_000_000 });
    const answer = await helperAnswer(
        {
            ACTIONS_ID_TOKEN_REQUEST_URL: "https://token.example/?x=1",
            ACTIONS_ID_TOKEN_REQUEST_TOKEN: "request",
        },
        (url, bearer) => {
            asked.push([url, bearer]);
            return Promise.resolve({ value: token });
        },
    );
    expect(asked).toEqual([
        [
            "https://token.example/?x=1&audience=https%3A%2F%2Fcache.cocreiamo.com",
            "request",
        ],
    ]);
    expect(answer).toEqual({
        headers: { Authorization: [`Bearer ${token}`] },
        expires: new Date((1_800_000_000 - 60) * 1000)
            .toISOString()
            .replace(".000Z", "Z"),
    });
    expect(answer.expires).toMatch(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$/);
    expect(
        await helperAnswer({}, () => Promise.reject(new Error("never asked"))),
    ).toEqual({ headers: {} });
    await expect(
        helperAnswer(
            {
                ACTIONS_ID_TOKEN_REQUEST_URL: "u",
                ACTIONS_ID_TOKEN_REQUEST_TOKEN: "t",
            },
            () => Promise.resolve({}),
        ),
    ).rejects.toThrow(/without a value/);
    expect(expiryOf("not-a-token")).toBeUndefined();
    expect(expiryOf(tokenWith({ sub: "x" }))).toBeUndefined();
});

test("the credential helper answers with no header, never with an empty output, when the token cannot be had", async () => {
    const warnings: string[] = [];
    const answer = await helperAnswerOrNone(
        {
            ACTIONS_ID_TOKEN_REQUEST_URL: "u",
            ACTIONS_ID_TOKEN_REQUEST_TOKEN: "t",
        },
        () => Promise.reject(new Error("the token service answered 403")),
        (message) => warnings.push(message),
    );
    expect(answer).toEqual({ headers: {} });
    expect(warnings).toEqual(["the token service answered 403"]);
});

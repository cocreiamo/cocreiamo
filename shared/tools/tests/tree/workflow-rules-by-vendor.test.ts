// The generic rules of the workflows are the vendors': zizmor audits the triggers, the expressions in
// shell and the permissions of every workflow (`mise run workflows:check` runs it), and the CUE
// vocabulary of shared/ci requires the timeout of every job at generation. Each test gives the vendor
// a deliberately wrong workflow and expects its finding; the guards of src/lib/workflow-guards.ts keep
// only what neither covers (the kill switch, the merge gate, the runner hardening).
import { spawnSync } from "../../../core/src/process.ts";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { expect, test } from "vitest";

import { verifies } from "../../../core/src/testing.ts";
import { countOf, readThreshold } from "../../src/lib/thresholds.ts";

const ROOT = resolve(import.meta.dirname, "../../../..");

const WORKFLOW = (on: string, extra = "", top = "permissions: {}\n") =>
    `name: W\non: ${on}\n${top}jobs:\n  j:\n    runs-on: ubuntu-24.04\n    timeout-minutes: 5\n    permissions: {}\n${extra}    steps:\n      - run: echo hi\n`;

/** The audits zizmor reports for a workflow text (rule names). */
function audits(text: string): string[] {
    const dir = mkdtempSync(join(tmpdir(), "zizmor-"));
    try {
        writeFileSync(join(dir, "w.yml"), text);
        const result = spawnSync(
            "zizmor",
            [
                "--offline",
                "--no-progress",
                "--color",
                "never",
                "--format",
                "plain",
                join(dir, "w.yml"),
            ],
            { encoding: "utf8" },
        );
        return [...result.stdout.matchAll(/^(?:error|warning)\[([a-z-]+)\]/gm)]
            .map((m) => m[1] ?? "")
            .toSorted();
    } finally {
        rmSync(dir, { recursive: true, force: true });
    }
}

verifies(
    "workflowsNeverRunOnPullRequestTarget",
    () => expect(audits(WORKFLOW("push"))).not.toContain("dangerous-triggers"),
    () =>
        expect(audits(WORKFLOW("pull_request_target"))).toContain(
            "dangerous-triggers",
        ),
);

verifies(
    "workflowShellHoldsNoExpression",
    () => expect(audits(WORKFLOW("push"))).not.toContain("template-injection"),
    () => {
        const bad = WORKFLOW("push").replace(
            "echo hi",
            "echo ${{ github.event.head_commit.message }}",
        );
        expect(audits(bad)).toContain("template-injection");
    },
);

verifies(
    "workflowsDeclareMinimalPermissions",
    () =>
        expect(audits(WORKFLOW("push"))).not.toContain("excessive-permissions"),
    () =>
        expect(
            audits(
                WORKFLOW("push", "", "").replace(
                    "    permissions: {}\n",
                    "    permissions: write-all\n",
                ),
            ),
        ).toContain("excessive-permissions"),
);

const TIMEOUT = /timeoutMinutes:\s*int & >0 & <=\d+/;

verifies(
    "everyJobHasTimeout",
    () =>
        expect(
            readFileSync(join(ROOT, "shared/ci/workflow.cue"), "utf8"),
        ).toMatch(TIMEOUT),
    () => expect("timeoutMinutes: int").not.toMatch(TIMEOUT),
);

test("a checkout that keeps its credential is zizmor's artipacked finding", () => {
    const step = (extra: string) =>
        WORKFLOW("push").replace(
            "      - run: echo hi\n",
            `      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1\n${extra}      - run: echo hi\n`,
        );
    expect(audits(step(""))).toContain("artipacked");
    expect(
        audits(step("        with:\n          persist-credentials: false\n")),
    ).not.toContain("artipacked");
});

/** The two vocabularies of workflows, each with a step of its own kind. */
const VOCABULARIES = [
    { pkg: "./.github/pipeline", step: '{run: "mise run x"}' },
    { pkg: "./shared/ci", step: '{task: "x"}' },
] as const;

/** Whether CUE accepts a job of a vocabulary with `fields` added to a minimal one, and `steps` (its own step by default). */
function cueAccepts(
    { pkg, step }: (typeof VOCABULARIES)[number],
    fields: string,
    steps: string = step,
): boolean {
    const job = `#Job & {timeoutMinutes: 5, permissions: {}, steps: [${steps}], ${fields}}`;
    const result = spawnSync("cue", ["export", pkg, "-e", `(${job}).out`], {
        cwd: ROOT,
        encoding: "utf8",
    });
    return result.status === 0;
}

test("a generated job runs on a runner image named by its version", () => {
    for (const vocabulary of VOCABULARIES) {
        const { pkg } = vocabulary;
        expect(cueAccepts(vocabulary, 'runsOn: "ubuntu-24.04"'), pkg).toBe(
            true,
        );
        expect(cueAccepts(vocabulary, 'runsOn: "ubuntu-latest"'), pkg).toBe(
            false,
        );
        expect(
            cueAccepts(vocabulary, 'runsOn: "${{ inputs.runner }}"'),
            pkg,
        ).toBe(false);
    }
});

test("a generated upload keeps its artifact no longer than the threshold of the model", () => {
    const days = countOf(
        readThreshold(
            join(ROOT, "shared/requirements"),
            "everyUploadedArtifactIsKeptBriefly",
            "maxRetentionDays",
        ),
        "maxRetentionDays",
    );
    const upload = (retention: string) =>
        `{uses: "actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9", with: {name: "a", path: "p"${retention}}}`;
    for (const vocabulary of VOCABULARIES) {
        const { pkg } = vocabulary;
        const accepts = (retention: string) =>
            cueAccepts(
                vocabulary,
                "",
                `${vocabulary.step}, ${upload(retention)}`,
            );
        expect(accepts(`, "retention-days": ${String(days)}`), pkg).toBe(true);
        expect(accepts(`, "retention-days": ${String(days + 1)}`), pkg).toBe(
            false,
        );
        expect(accepts(`, "retention-days": 0`), pkg).toBe(false);
        expect(accepts(""), `${pkg}: the default is ninety days`).toBe(false);
    }
});

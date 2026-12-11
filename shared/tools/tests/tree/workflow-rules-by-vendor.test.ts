// The generic rules of the workflows are the vendors': zizmor audits the triggers, the expressions in
// shell and the permissions of every workflow (`mise run workflows:check` runs it), and the CUE
// vocabulary of shared/ci requires the timeout of every job at generation. Each test gives the vendor
// a deliberately wrong workflow and expects its finding; the guards of src/lib/workflow-guards.ts keep
// only what neither covers (the kill switch, the merge gate, the runner hardening).
import { spawnSync } from "../../../core/src/process.ts";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { expect } from "vitest";

import { verifies } from "../../../core/src/testing.ts";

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

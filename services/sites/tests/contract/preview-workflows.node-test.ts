// The workflow that holds the credential of a preview bucket is the default branch's (requirement
// aPreviewIsPublishedByTheDefaultBranch, ADR 0002). The check reads the text of the workflows.
import assert from "node:assert/strict";
import { readdirSync, readFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { describe, test } from "node:test";
import { fileURLToPath } from "node:url";

const folder = resolve(dirname(fileURLToPath(import.meta.url)), "../../../../.github/workflows");

const startedByWorkflowRun = (yaml: string): boolean =>
    /^on:\s*\n\s+workflow_run:/m.test(yaml) && !/^\s+(pull_request|pull_request_target|push|workflow_dispatch):/m.test(yaml);

export function previewFaults(workflows: Record<string, string>): string[] {
    const faults: string[] = [];
    for (const [name, yaml] of Object.entries(workflows)) {
        // A caller that only hands the token to a reusable workflow, by name, holds it in no step of its own;
        // the rule on callers below covers it.
        if (!/^\s+steps:[\s\S]*secrets\.PREVIEW_R2_/m.test(yaml)) continue;
        if (!/^on:\s*\n\s+workflow_call:/m.test(yaml)) faults.push(`${name}: reads the preview token and is not reusable`);
        for (const block of yaml.split(/uses: actions\/checkout@/).slice(1))
            if (!/with:[\s\S]*?repository: cocreiamo\/cocreiamo/.test(block.split(/\n\s+- /)[0] ?? ""))
                faults.push(`${name}: checks out the repository of the pull request`);
        if (!yaml.includes("^[1-9][0-9]{0,8}$")) faults.push(`${name}: does not validate the number of the pull request`);
        if (/github\.event\.pull_request\./.test(yaml)) faults.push(`${name}: reads the pull request instead of the event of the build`);
        for (const [caller, other] of Object.entries(workflows))
            if (other.includes(`workflows/${name}`) && !startedByWorkflowRun(other))
                faults.push(`${caller}: calls ${name} without being started by workflow_run alone`);
    }
    return faults;
}

describe("the workflow that holds the token of a preview", () => {
    test("test_a_preview_is_published_by_the_default_branch", () => {
        const all = Object.fromEntries(
            readdirSync(folder)
                .filter((name) => name.endsWith(".yml"))
                .map((name) => [name, readFileSync(resolve(folder, name), "utf8")]),
        );
        assert.ok(Object.values(all).some((yaml) => /secrets\.PREVIEW_R2_/.test(yaml)));
        assert.deepEqual(previewFaults(all), []);
    });

    test("test_a_preview_is_published_by_the_default_branch_detects_violation", () => {
        const publisher =
            "on:\n  workflow_call:\njobs:\n  a:\n    steps:\n      - uses: actions/checkout@x\n        with:\n          repository: cocreiamo/cocreiamo\n      - run: '[[ \"$N\" =~ ^[1-9][0-9]{0,8}$ ]]'\n        env:\n          K: ${{ secrets.PREVIEW_R2_KEY }}\n";
        const caller = (trigger: string): string => `on:\n  ${trigger}:\njobs:\n  a:\n    uses: ./.github/workflows/p.yml\n`;
        assert.deepEqual(previewFaults({ "p.yml": publisher, "c.yml": caller("workflow_run") }), []);
        assert.equal(previewFaults({ "p.yml": publisher, "c.yml": caller("pull_request") }).length, 1);
        assert.equal(
            previewFaults({ "p.yml": publisher.replace("repository: cocreiamo/cocreiamo", "ref: x"), "c.yml": caller("workflow_run") })
                .length,
            1,
        );
        assert.equal(previewFaults({ "p.yml": publisher.replace("[1-9][0-9]{0,8}", "x"), "c.yml": caller("workflow_run") }).length, 1);
        const passes = (trigger: string): string => `${caller(trigger)}    secrets:\n      K: \${{ secrets.PREVIEW_R2_KEY }}\n`;
        assert.deepEqual(previewFaults({ "p.yml": publisher, "c.yml": passes("workflow_run") }), []);
        assert.equal(previewFaults({ "p.yml": publisher, "c.yml": passes("pull_request") }).length, 1);
        const reads = `${caller("workflow_run")}  b:\n    steps:\n      - run: x\n        env:\n          K: \${{ secrets.PREVIEW_R2_KEY }}\n`;
        assert.ok(previewFaults({ "p.yml": publisher, "c.yml": reads }).includes("c.yml: reads the preview token and is not reusable"));
    });
});

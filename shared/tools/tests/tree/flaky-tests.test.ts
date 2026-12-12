import { readFileSync } from "node:fs";
import { join } from "node:path";

import { parseYamlText } from "../../../core/src/index.ts";
import { fitness } from "../../../core/src/testing.ts";
import { MONOREPO } from "../helpers/tree-roots.ts";

interface Step {
    readonly id?: string;
    readonly if?: string;
    readonly uses?: string;
    readonly run?: string;
    readonly "continue-on-error"?: string | boolean;
    readonly with?: Readonly<Record<string, unknown>>;
}
interface Workflows {
    /** The steps of the one job of check.yml. */
    readonly steps: readonly Step[];
    /** The `test-results` each job of ci.yml passes to check.yml. */
    readonly testResults: Readonly<Record<string, unknown>>;
}

const read = (file: string): unknown =>
    parseYamlText(file, readFileSync(join(MONOREPO, file), "utf8"));

function workflows(): Workflows {
    const check = read(".github/workflows/check.yml") as {
        jobs: { check: { steps: Step[] } };
    };
    const ci = read(".github/workflows/ci.yml") as {
        jobs: Record<string, { with?: Record<string, unknown> }>;
    };
    return {
        steps: check.jobs.check.steps,
        testResults: Object.fromEntries(
            Object.entries(ci.jobs).map(([name, job]) => [
                name,
                job.with?.["test-results"],
            ]),
        ),
    };
}

const PINNED = /^trunk-io\/analytics-uploader@[0-9a-f]{40}$/;
const VERSION = /^\d+\.\d+\.\d+$/;

/** What makes the jobs that only run tests fail to reach Trunk Flaky Tests, or pass a failure Trunk did not quarantine. */
function faults(w: Workflows): string[] {
    const found: string[] = [];
    const task = w.steps.find((s) => s.id === "task");
    const upload = w.steps.find((s) => s.uses?.startsWith("trunk-io/"));
    const gate = w.steps.find((s) =>
        s.run?.startsWith("mise run //:ci:report-failure"),
    );
    if (!String(task?.["continue-on-error"]).includes("inputs.test-results"))
        found.push("the task fails the job before its results are uploaded");
    if (upload === undefined) found.push("no step uploads the test results");
    else {
        if (!PINNED.test(upload.uses ?? ""))
            found.push("the uploader is not pinned by commit");
        for (const key of ["cli-version", "trunk-cli-version"])
            if (!VERSION.test(String(upload.with?.[key])))
                found.push(`${key} is not an exact version`);
        if (
            upload.with?.["previous-step-outcome"] !==
            "${{ steps.task.outcome }}"
        )
            found.push("the uploader does not judge the outcome of the task");
    }
    if (
        gate === undefined ||
        !gate.if?.includes("steps.task.outcome == 'failure'") ||
        !gate.if.includes(`steps.${upload?.id ?? "?"}.outcome != 'success'`)
    )
        found.push("a failure Trunk did not quarantine does not fail the job");
    for (const [job, kind] of [
        ["whole-tree", "junit"],
        ["affected", "bazel"],
    ] as const)
        if (w.testResults[job] !== kind)
            found.push(`the job ${job} does not upload its ${kind} results`);
    return found;
}

const real = workflows();

fitness("flakyTestsAreQuarantinedByTheAdoptedService", {
    check: faults,
    conforming: real,
    violating: {
        input: {
            steps: real.steps.map((s) =>
                s.uses?.startsWith("trunk-io/")
                    ? {
                          ...s,
                          uses: "trunk-io/analytics-uploader@v3",
                          with: { ...s.with, "cli-version": "latest" },
                      }
                    : s.run?.startsWith("mise run //:ci:report-failure")
                      ? { ...s, if: "false" }
                      : s,
            ),
            testResults: { ...real.testResults, affected: undefined },
        },
        violations: [
            "the uploader is not pinned by commit",
            "cli-version is not an exact version",
            "a failure Trunk did not quarantine does not fail the job",
            "the job affected does not upload its bazel results",
        ],
    },
});

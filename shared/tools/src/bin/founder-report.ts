// founder-report: the founder's preflight, everything only the founder can do (see src/lib/founder.ts).
// `mise run founder:report [-- --root DIR ...] [--no-plan]`
import { existsSync } from "node:fs";
import { basename, join, resolve } from "node:path";
import { parseArgs } from "node:util";

import { capture, facts, main } from "../../../core/src/index.ts";
import { readRecords } from "../../../core/src/work.ts";
import { preflight, render, type Gathered } from "../lib/founder.ts";

function exitOf(program: string, args: readonly string[]): number {
    try {
        capture(program, args);
        return 0;
    } catch (error) {
        const status = /failed with (\d+)/.exec(String(error))?.[1];
        return status === undefined ? 1 : Number(status);
    }
}

function waitingRuns(): Gathered["approvals"] {
    return Object.entries(facts.flow.repositories).flatMap(
        ([name, repository]) => {
            const full = `${repository.owner}/${name}`;
            const answer = JSON.parse(
                capture("gh", [
                    "api",
                    `repos/${full}/actions/runs?status=waiting&per_page=20`,
                ]),
            ) as {
                workflow_runs?: { id: number; name: string }[];
            };
            return (answer.workflow_runs ?? []).map((run) => ({
                repository: full,
                id: run.id,
                workflow: run.name,
            }));
        },
    );
}

await main(() => {
    const { values } = parseArgs({
        options: {
            root: { type: "string", multiple: true },
            "no-plan": { type: "boolean", default: false },
        },
    });
    const here = process.env["MISE_PROJECT_ROOT"] || process.cwd();
    const roots = (values.root ?? [here])
        .map((r) => resolve(r))
        .filter((r) => existsSync(join(r, "work")));
    const gcloud =
        exitOf("gcloud", [
            "auth",
            "print-access-token",
            "--verbosity=error",
        ]) === 0
            ? "signed-in"
            : "expired";
    const bootstrapPlan =
        values["no-plan"] || gcloud === "expired"
            ? null
            : exitOf("mise", [
                  "run",
                  "//infrastructure:bootstrap",
                  "--",
                  "plan",
                  "-detailed-exitcode",
                  "-lock=false",
              ]);
    const gathered: Gathered = {
        gcloud,
        bootstrapPlan,
        approvals: waitingRuns(),
        records: roots.map((root) => ({
            folder: basename(root),
            records: readRecords(root),
        })),
    };
    process.stdout.write(render(preflight(gathered)));
});

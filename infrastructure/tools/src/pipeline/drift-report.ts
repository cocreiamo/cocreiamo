// Writes a drift as the problem report of the pull request the workflow opens (ADR-0010).
//
// Usage: pipeline-drift-report <summary file> <run url>
//
// The summary is the one the plan wrote: addresses and actions, never a value (ADR-0008). It becomes the
// evidence of a work record of type problem report under work/. The pull request is the one branch
// `drift/open` of peter-evans/create-pull-request, which opens it or updates the open one and signs the
// commit; this task only writes the record in the working tree and says its day and file in GITHUB_OUTPUT.
// It runs in the folder `infrastructure/`: the files are written there.
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { type Context, finish, refuse, writeOutput } from "./context.ts";

const WHO = "platform / drift-check (none)";

export function record(
    day: string,
    who: string,
    evidence: string,
    log: string,
): string {
    return `---
type: problem-report
state: open
owner: platform
author: ${who} from infrastructure
created: "${day}"
priority: high
outcome: change
---

# Drift: the resources differ from the code

## Description

The daily comparison of every unit with the real resources found a difference (ADR-0010). Either the code changes to say what the resources are, or the resources are changed back. This record is closed when a plan of every unit reports no difference.

## Evidence

${evidence}
## Log

${log}
`;
}

export function driftReport(
    context: Context,
    argv: readonly string[],
): Promise<number> {
    return finish(context, () => {
        const [summary, run] = argv;
        if (summary === undefined || summary === "")
            refuse(1, "the summary file");
        if (run === undefined || run === "") refuse(1, "the run url");
        const now = `${context.now().toISOString().slice(0, 16)}Z`;
        const day = now.slice(0, 10);
        const file = `work/${day}-drift-the-resources-differ-from-the-code.md`;
        const log = `- ${now}, ${WHO}: found by the daily drift check, ${run}.`;

        mkdirSync(join(context.cwd, "work"), { recursive: true });
        writeFileSync(
            join(context.cwd, file),
            record(day, WHO, readFileSync(summary, "utf8"), log),
        );
        for (const line of [`day=${day}`, `record=${file}`])
            writeOutput(context, line);
        return 0;
    });
}

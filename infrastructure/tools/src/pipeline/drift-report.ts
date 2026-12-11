// Writes a drift, or with --alarms the alarms raised, as the problem report of the pull request the workflow opens (ADR-0010).
//
// Usage: pipeline-drift-report [--alarms] <evidence file> <run url>
//
// The summary is the one the plan wrote: addresses and actions, never a value (ADR-0008). It becomes the
// evidence of a work record of type problem report under work/. The pull request is the one branch
// of its kind (`drift/open` or `alarm/open`) of peter-evans/create-pull-request, which opens it or updates the open one and signs the
// commit; this task reads the record the branch already holds, so the log keeps the earlier days, writes the record
// in the working tree and says its day and file in GITHUB_OUTPUT.
// It runs in the folder `infrastructure/`: the files are written there.
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { type Context, finish, refuse, writeOutput } from "./context.ts";

const WHO = "platform / drift-check (none)";

/** What a record of the daily check is about: the drift of the resources, or an alarm that only notified. */
export interface Kind {
    /** The one branch of its pull request, opened or updated by the action that follows the task. */
    readonly branch: string;
    /** The name of the record after its day. */
    readonly slug: string;
    readonly title: string;
    readonly description: string;
    readonly opened: string;
    readonly still: string;
}

export const DRIFT: Kind = {
    branch: "drift/open",
    slug: "drift-the-resources-differ-from-the-code",
    title: "Drift: the resources differ from the code",
    description:
        "The daily comparison of every unit with the real resources found a difference (ADR-0010). Either the code changes to say what the resources are, or the resources are changed back. This record is closed when a plan of every unit reports no difference.",
    opened: "opened by the daily drift check",
    still: "still different",
};

export const ALARMS: Kind = {
    branch: "alarm/open",
    slug: "alarm-a-cost-or-status-alarm-is-raised",
    title: "Alarm: a cost or status alarm is raised",
    description:
        "The daily check read the alarms that otherwise only send an e-mail: a budget threshold crossed, or a heartbeat that stopped (requirement aCostOrStatusAlarmBecomesAWorkRecord). Find why, and act: lower the spending or raise the budget with the founder, or start again what stopped. This record is closed when the cause is dealt with.",
    opened: "opened by the daily check of the alarms",
    still: "still raised",
};

const suffixOf = (kind: Kind): string => `-${kind.slug}.md`;

/** What the record says of the earlier days, from its `## Log` heading on without the heading and the blank line. */
export function logOf(before: string): string {
    const lines = before.split("\n");
    const at = lines.indexOf("## Log");
    if (at === -1) return "";
    return lines
        .slice(at + 2)
        .join("\n")
        .replace(/\n+$/, "");
}

/** The record the branch of the open drift pull request already holds: its day and its log; none when there is no branch or no record. */
export function earlierRecord(
    context: Context,
    kind: Kind = DRIFT,
): { day: string; log: string } | null {
    const remote = `origin/${kind.branch}`;
    const fetched = context.exec("git", [
        "fetch",
        "--no-tags",
        "origin",
        `${kind.branch}:refs/remotes/${remote}`,
    ]);
    if (fetched.status !== 0) return null;
    const listed = context.exec("git", [
        "ls-tree",
        "--name-only",
        remote,
        "work/",
    ]);
    if (listed.status !== 0) return null;
    const name = listed.stdout
        .split("\n")
        .map((line) => line.trim())
        .find((line) => line.endsWith(suffixOf(kind)));
    if (name === undefined) return null;
    const shown = context.exec("git", ["show", `${remote}:./${name}`]);
    if (shown.status !== 0) return null;
    return {
        day: name.slice("work/".length, "work/".length + 10),
        log: logOf(shown.stdout),
    };
}

export function record(
    day: string,
    who: string,
    evidence: string,
    log: string,
    kind: Kind = DRIFT,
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

# ${kind.title}

## Description

${kind.description}

## Evidence

${evidence}
## Log

${log}
`;
}

export function driftReport(
    context: Context,
    argv: readonly string[],
    kind: Kind = DRIFT,
): Promise<number> {
    return finish(context, () => {
        const [summary, run] = argv;
        if (summary === undefined || summary === "")
            refuse(1, "the summary file");
        if (run === undefined || run === "") refuse(1, "the run url");
        const now = `${context.now().toISOString().slice(0, 16)}Z`;
        const earlier = earlierRecord(context, kind);
        const day = earlier?.day ?? now.slice(0, 10);
        const file = `work/${day}${suffixOf(kind)}`;
        const log =
            earlier === null
                ? `- ${now}, ${WHO}: ${kind.opened}, ${run}.`
                : `${earlier.log}\n- ${now}, ${WHO}: ${kind.still}, ${run}.`;

        mkdirSync(join(context.cwd, "work"), { recursive: true });
        writeFileSync(
            join(context.cwd, file),
            record(day, WHO, readFileSync(summary, "utf8"), log, kind),
        );
        for (const line of [`day=${day}`, `record=${file}`])
            writeOutput(context, line);
        return 0;
    });
}

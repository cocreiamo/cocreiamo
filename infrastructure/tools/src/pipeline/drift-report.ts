// Writes a drift as a problem report for the pull request the workflow opens, or updates when one is open (ADR-0010).
//
// Usage: pipeline-drift-report <summary file> <run url>
//
// The summary is the one the plan wrote: addresses and actions, never a value (ADR-0008). It becomes
// the evidence of a work record of type problem report under work/, on the branch drift/<date>, in a
// pull request. While such a pull request is open, a drift that lasts updates its record and does
// not open another. This task only writes the record in the working tree and says the branch and
// the day in GITHUB_OUTPUT; the step that follows in the workflow commits them, signed, and opens or
// updates the pull request (with the token of the App that proposes updates).
//
// Needs GH_TOKEN (to read the open pull request) and GITHUB_REPOSITORY. The index of the records is
// generated and never committed. It runs in the folder `infrastructure/` of the monorepo: the files
// are written there.
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { type Context, finish, refuse, writeOutput } from "./context.ts";

const WHO = "platform / drift-check (none)";

/** What a record of the daily check is about: the drift of the resources, or an alarm that only notified. */
export interface Kind {
    /** The prefix of the branch of its pull request. */
    readonly prefix: string;
    /** The name of the record after its day. */
    readonly slug: string;
    readonly title: string;
    readonly description: string;
    readonly opened: string;
    readonly still: string;
}

export const DRIFT: Kind = {
    prefix: "drift/",
    slug: "drift-the-resources-differ-from-the-code",
    title: "Drift: the resources differ from the code",
    description:
        "The daily comparison of every unit with the real resources found a difference (ADR-0010). Either the code changes to say what the resources are, or the resources are changed back. This record is closed when a plan of every unit reports no difference.",
    opened: "opened by the daily drift check",
    still: "still different",
};

export const ALARMS: Kind = {
    prefix: "alarm/",
    slug: "alarm-a-cost-or-status-alarm-is-raised",
    title: "Alarm: a cost or status alarm is raised",
    description:
        "The daily check read the alarms that otherwise only send an e-mail: a budget threshold crossed, or a heartbeat that stopped (requirement aCostOrStatusAlarmBecomesAWorkRecord). Find why, and act: lower the spending or raise the budget with the founder, or start again what stopped. This record is closed when the cause is dealt with.",
    opened: "opened by the daily check of the alarms",
    still: "still raised",
};

export interface OpenDrift {
    readonly number: number;
    readonly headRefName: string;
}

/** The first open pull request whose branch is a drift's (or of the kind given), if any. */
export function openDrift(
    listing: string,
    kind: Kind = DRIFT,
): OpenDrift | null {
    const found = (
        JSON.parse(listing === "" ? "[]" : listing) as OpenDrift[]
    ).find((pull) => pull.headRefName.startsWith(kind.prefix));
    return found ?? null;
}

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
        const repository = context.env["GITHUB_REPOSITORY"];
        if (repository === undefined || repository === "")
            refuse(1, "GITHUB_REPOSITORY is not set");
        const now = `${context.now().toISOString().slice(0, 16)}Z`;
        let day = now.slice(0, 10);

        const listed = context.exec("gh", [
            "pr",
            "list",
            "--repo",
            repository,
            "--state",
            "open",
            "--base",
            "main",
            "--json",
            "number,headRefName",
        ]);
        const open =
            listed.status === 0 ? openDrift(listed.stdout.trim(), kind) : null;
        let number = "";
        let branch = `${kind.prefix}${day}`;
        if (open !== null) {
            number = String(open.number);
            branch = open.headRefName;
            day = branch.slice(kind.prefix.length);
        }
        // The path of this folder from the root of the repository; empty outside one.
        const shown = context.exec("git", ["rev-parse", "--show-prefix"], {
            cwd: context.cwd,
        });
        const prefix = shown.status === 0 ? shown.stdout.trim() : "";
        const file = `work/${day}-${kind.slug}.md`;

        let log = `- ${now}, ${WHO}: ${kind.opened}, ${run}.`;
        if (number !== "") {
            const content = context.exec("gh", [
                "api",
                `repos/${repository}/contents/${prefix}${file}?ref=${branch}`,
                "--jq",
                ".content",
            ]);
            if (content.status !== 0)
                refuse(
                    1,
                    "the record of the open pull request could not be read",
                );
            const before = Buffer.from(
                content.stdout.trim(),
                "base64",
            ).toString("utf8");
            log = `${logOf(before)}\n- ${now}, ${WHO}: ${kind.still}, ${run}.`;
        }

        mkdirSync(join(context.cwd, "work"), { recursive: true });
        writeFileSync(
            join(context.cwd, file),
            record(day, WHO, readFileSync(summary, "utf8"), log, kind),
        );
        for (const line of [
            `branch=${branch}`,
            `day=${day}`,
            `record=${file}`,
            `number=${number}`,
        ])
            writeOutput(context, line);
        return 0;
    });
}

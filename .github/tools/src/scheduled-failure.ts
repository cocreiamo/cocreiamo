// A failed scheduled run is told to someone (requirement aFailedScheduledRunOpensOrUpdatesOneWorkRecord): it
// writes one problem report per workflow, naming the failed jobs and steps and linking the run, and the
// step that follows commits it, signed, and opens or updates the pull request. One record exists per
// workflow, found by its `source` field: an open pull request of the workflow is updated, else a record
// already open on the default branch gets a new Log line, else a record is opened. A line names the
// failed jobs and steps, never a value.
import { capture } from "../../../shared/core/src/index.ts";
import {
    DATED_COST_OF_DELAY,
    parse,
    readRecords,
    recordText,
    titleSlug,
} from "../../../shared/core/src/work.ts";

export const WHO = "platform / scheduled-run-report (none)";

/** One job of the failed run, as the platform lists it. */
export interface Job {
    readonly name: string;
    readonly conclusion: string | null;
    readonly steps: readonly {
        readonly name: string;
        readonly conclusion: string | null;
    }[];
}

/** What the command touches outside its own memory: the run, the open pull requests, the branch, the records. */
export interface Source {
    jobs(): readonly Job[];
    /** The head branches of the open pull requests to the default branch. */
    openHeads(): readonly string[];
    /** The text of a file on a branch, or null when the branch holds none. */
    onBranch(branch: string, path: string): string | null;
    /** The records of the default branch: stem and text. */
    records(): readonly (readonly [string, string])[];
}

export interface Failure {
    readonly workflow: string;
    readonly run: string;
    readonly now: Date;
}

export interface Report {
    readonly branch: string;
    readonly record: string;
    readonly title: string;
    readonly text: string;
}

/** The workflow's name as a word of a file and of a branch: lower case, one dash between runs of other characters. */
export function slugOf(workflow: string): string {
    return workflow
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, "-")
        .replace(/^-|-$/g, "");
}

/** The failed jobs, each with its failed steps: `Job (step, step); Job`. */
export function failedOf(jobs: readonly Job[]): string {
    const failed = jobs
        .filter((job) => job.conclusion === "failure")
        .map((job) => {
            const steps = job.steps
                .filter((step) => step.conclusion === "failure")
                .map((step) => step.name);
            return steps.length > 0
                ? `${job.name} (${steps.join(", ")})`
                : job.name;
        });
    return failed.length > 0 ? failed.join("; ") : "no job is marked failed";
}

const minute = (when: Date): string => when.toISOString().slice(0, 16) + "Z";
const day = (when: Date): string => when.toISOString().slice(0, 10);

/** The Log line of one failure. */
export function lineOf(failed: string, failure: Failure): string {
    return `- ${minute(failure.now)}, ${WHO}: failed, ${failed}, ${failure.run}.`;
}

/** The record that reports `failure`, and the branch it goes on. */
export function report(source: Source, failure: Failure): Report {
    const slug = slugOf(failure.workflow);
    const kind = `scheduled-run:${slug}`;
    const failed = failedOf(source.jobs());
    const line = lineOf(failed, failure);
    const title = `chore: record the failed scheduled run of ${failure.workflow}`;
    const open = source
        .openHeads()
        .find((head) =>
            new RegExp(`^failed-run/${slug}-\\d{4}-\\d{2}-\\d{2}$`).test(head),
        );
    if (open !== undefined) {
        const when = open.slice(-10);
        const path = `work/${when}-scheduled-run-${slug}-failed.md`;
        const before = source.onBranch(open, path);
        if (before !== null)
            return {
                branch: open,
                record: path,
                title,
                text: `${before.replace(/\n+$/, "")}\n${line}\n`,
            };
    }
    for (const [stem, text] of source.records()) {
        const fields = parse(text)?.fields;
        if (
            fields?.["source"] === kind &&
            (fields["state"] === "open" || fields["state"] === "in-progress")
        )
            return {
                branch: `failed-run/${slug}-${day(failure.now)}`,
                record: `work/${stem}.md`,
                title,
                text: `${text.replace(/\n+$/, "")}\n${line}\n`,
            };
    }
    const created = day(failure.now);
    return {
        branch: `failed-run/${slug}-${created}`,
        record: `work/${created}-scheduled-run-${titleSlug(slug)}-failed.md`,
        title,
        text: recordText({
            kind: "problem-report",
            owner: "platform",
            author: WHO,
            created,
            title: `A scheduled run of ${failure.workflow} failed`,
            costOfDelay: DATED_COST_OF_DELAY,
            priority: "high",
            source: kind,
            reason: "an alert of a failed scheduled run; it satisfies no requirement",
            description: `A scheduled run of the workflow \`${failure.workflow}\` failed. Every later failure of it adds a line to the Log and opens no other record. It is closed when the cause is fixed and a scheduled run is green again.`,
            evidence: `${failed}, ${failure.run}.`,
            note: `${WHO}: failed, ${failed}, ${failure.run}.`,
        }),
    };
}

const gh = (...args: string[]): string => capture("gh", args);

/** The platform as `gh` shows it. */
export function ghSource(
    repository: string,
    runId: string,
    base: string,
    root: string,
): Source {
    return {
        jobs: () =>
            gh(
                "api",
                `repos/${repository}/actions/runs/${runId}/jobs`,
                "--paginate",
                "--jq",
                ".jobs[] | {name, conclusion, steps: [.steps[]? | {name, conclusion}]}",
            )
                .split("\n")
                .filter((row) => row.trim() !== "")
                .map((row) => JSON.parse(row) as Job),
        openHeads: () =>
            gh(
                "pr",
                "list",
                "--repo",
                repository,
                "--state",
                "open",
                "--base",
                base,
                "--json",
                "headRefName",
                "--jq",
                ".[].headRefName",
            )
                .split("\n")
                .filter((row) => row !== ""),
        onBranch: (branch, path) => {
            try {
                return Buffer.from(
                    gh(
                        "api",
                        `repos/${repository}/contents/${path}?ref=${branch}`,
                        "--jq",
                        ".content",
                    ),
                    "base64",
                ).toString("utf8");
            } catch {
                return null;
            }
        },
        records: () => readRecords(root),
    };
}

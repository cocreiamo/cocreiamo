// `mise run metrics:report-dora [-- --since yyyy-mm-dd --until yyyy-mm-dd --write FILE --json]`
// The four DORA measures per week, read through `gh api` with a token that may only read (actions, pull
// requests, contents: the default token of a job). Needs GITHUB_REPOSITORY or a folder whose remote gh knows.
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { parseArgs } from "node:util";

import { capture, main } from "../../../core/src/index.ts";
import {
    DEFAULT_SINCE,
    DEPLOY_WORKFLOWS,
    median,
    render,
    weekly,
    type Pull,
    type Run,
} from "../lib/dora.ts";
import { report } from "../lib/metrics.ts";

const PULLS = `query($owner: String!, $name: String!, $endCursor: String) {
  repository(owner: $owner, name: $name) {
    pullRequests(states: MERGED, baseRefName: "main", first: 100, after: $endCursor,
                 orderBy: {field: UPDATED_AT, direction: DESC}) {
      nodes { number mergedAt commits(first: 1) { nodes { commit { authoredDate } } } }
      pageInfo { hasNextPage endCursor }
    }
  }
}`;

const lines = (output: string): unknown[] =>
    output
        .split("\n")
        .filter((line) => line.trim() !== "")
        .map((line) => JSON.parse(line) as unknown);

function runsOf(repository: string, since: string): Run[] {
    const created = encodeURIComponent(`>=${since}`);
    return DEPLOY_WORKFLOWS.flatMap((workflow) =>
        lines(
            capture("gh", [
                "api",
                "--paginate",
                `repos/${repository}/actions/workflows/${workflow}/runs?branch=main&status=completed&per_page=100&created=${created}`,
                "-q",
                ".workflow_runs[] | {conclusion, started: .run_started_at, finished: .updated_at}",
            ]),
        ).map((row) => ({ ...(row as Omit<Run, "workflow">), workflow })),
    );
}

function pullsOf(repository: string): Pull[] {
    const [owner = "", name = ""] = repository.split("/");
    return lines(
        capture("gh", [
            "api",
            "graphql",
            "--paginate",
            "-f",
            `query=${PULLS}`,
            "-F",
            `owner=${owner}`,
            "-F",
            `name=${name}`,
            "-q",
            ".data.repository.pullRequests.nodes[] | {merged: .mergedAt, first_commit: .commits.nodes[0].commit.authoredDate}",
        ]),
    ) as Pull[];
}

await main(() => {
    const { values } = parseArgs({
        options: {
            root: {
                type: "string",
                default: process.env["MISE_PROJECT_ROOT"] ?? process.cwd(),
            },
            since: { type: "string", default: DEFAULT_SINCE },
            until: {
                type: "string",
                default: new Date().toISOString().slice(0, 10),
            },
            write: { type: "string" },
            json: { type: "boolean", default: false },
        },
    });
    for (const [flag, day] of [
        ["--since", values.since],
        ["--until", values.until],
    ] as const)
        if (!/^\d{4}-\d{2}-\d{2}$/.test(day))
            throw new Error(
                `metrics:report-dora: ${flag} is a date yyyy-mm-dd`,
            );
    if (values.until < values.since)
        throw new Error("metrics:report-dora: --until is before --since");
    const repository =
        process.env["GITHUB_REPOSITORY"] ??
        capture("gh", [
            "api",
            "repos/{owner}/{repo}",
            "-q",
            ".full_name",
        ]).trim();
    const table = weekly(
        runsOf(repository, values.since),
        pullsOf(repository),
        values.since,
        values.until,
    );
    const incidents = report(
        resolve(values.root),
        values.since,
        values.until,
    ).problem_reports;
    const recovery = median(
        incidents.flatMap((r) =>
            r.recovery_minutes === null ? [] : [r.recovery_minutes],
        ),
    );
    const text = values.json
        ? `${JSON.stringify({ weeks: table, incidents_opened: incidents.length }, null, 2)}\n`
        : render(table, values.since, values.until, incidents.length, recovery);
    if (values.write === undefined) process.stdout.write(text);
    else {
        mkdirSync(dirname(values.write), { recursive: true });
        writeFileSync(values.write, text);
    }
});

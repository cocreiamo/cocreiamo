// dora-report: the four DORA measures from the runs of the pipeline (see src/lib/dora.ts).
import { writeFileSync } from "node:fs";
import { parseArgs } from "node:util";

import { facts, main } from "../../../core/src/index.ts";
import type { RepositoryName } from "../../../core/src/facts.ts";
import { commandRunner } from "../../../core/src/process.ts";
import { dayOf, isoDay } from "../../../core/src/work.ts";
import { readRuns, render, weekly } from "../lib/dora.ts";

const MONOREPO: RepositoryName = "cocreiamo";
/** The period read when none is given: twelve weeks, so a read stays a handful of pages per workflow. */
const DEFAULT_DAYS = 84;

await main(() => {
    const { values } = parseArgs({
        options: {
            since: { type: "string" },
            until: { type: "string" },
            write: { type: "string" },
            json: { type: "boolean", default: false },
        },
    });
    for (const [flag, value] of [
        ["--since", values.since],
        ["--until", values.until],
    ] as const)
        if (value !== undefined && dayOf(value) === null)
            throw new Error(
                `metrics:report-dora: ${flag} is a date yyyy-mm-dd`,
            );
    const until = values.until ?? isoDay(new Date());
    const since =
        values.since ??
        isoDay(
            new Date(
                Date.parse(`${until}T00:00:00Z`) - DEFAULT_DAYS * 86_400_000,
            ),
        );
    if (until < since)
        throw new Error("metrics:report-dora: --until is before --since");
    const repository = `cocreiamo/${MONOREPO}`;
    const workflows = facts.deployWorkflows;
    const weeks = weekly(
        readRuns(commandRunner, repository, workflows, since),
        since,
        until,
    );
    const text = values.json
        ? `${JSON.stringify({ since, until, weeks }, null, 2)}\n`
        : render(weeks, workflows, since, until);
    if (values.write === undefined) process.stdout.write(text);
    else writeFileSync(values.write, text);
});

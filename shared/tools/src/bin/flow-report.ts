// flow-report: the daily flow of each monorepo from GitHub (see src/lib/flow.ts).
// `mise run flow:report [-- --today yyyy-mm-dd] [--write architecture/metrics/flow.csv] [--alarms] [--input DIR]`
import {
    appendFileSync,
    existsSync,
    mkdirSync,
    readFileSync,
    writeFileSync,
} from "node:fs";
import { dirname, join, resolve } from "node:path";
import { parseArgs } from "node:util";

import { capture, facts, main } from "../../../core/src/index.ts";
import { dayOf, parse, readRecords } from "../../../core/src/work.ts";
import {
    PULL_REQUESTS_QUERY,
    SUITES_QUERY,
    WAITING_FOUNDER,
    alarms,
    failedSuites,
    flowLine,
    flowLines,
    measure,
    missedRunning,
    parseFlow,
    parsePulls,
    parseQueueRuns,
    parseSuites,
    type Read,
    type RepositoryFacts,
    type Waiting,
} from "../lib/flow.ts";

const flow = facts.flow;

/** One read of GitHub through gh, answered from gh's cache when the same read was made within the day. */
function gh(args: readonly string[]): unknown {
    return JSON.parse(capture("gh", ["api", "--cache", flow.cache, ...args]));
}

function readRepository(
    name: string,
    repository: RepositoryFacts,
    input: string | undefined,
): Read {
    const fixture = (part: string): unknown =>
        JSON.parse(
            readFileSync(join(input ?? "", `${name}.${part}.json`), "utf8"),
        );
    const pulls = parsePulls(
        input !== undefined
            ? fixture("pulls")
            : gh([
                  "graphql",
                  "-F",
                  `owner=${repository.owner}`,
                  "-F",
                  `name=${name}`,
                  "-f",
                  `query=${PULL_REQUESTS_QUERY}`,
              ]),
    );
    const queue = parseQueueRuns(
        input !== undefined
            ? fixture("runs")
            : gh([
                  `repos/${repository.owner}/${name}/actions/runs?event=${repository.queue.event}&per_page=${String(flow.bound)}`,
              ]),
        repository.queue,
    );
    const ids = failedSuites(queue, flow.bound);
    const suites =
        ids.length === 0
            ? new Map()
            : parseSuites(
                  input !== undefined
                      ? fixture("suites")
                      : gh([
                            "graphql",
                            ...ids.flatMap((id) => ["-f", `ids[]=${id}`]),
                            "-f",
                            `query=${SUITES_QUERY}`,
                        ]),
              );
    return { ...pulls, queue, suites };
}

/** The open records of `root` labelled waiting-founder, from the commit that last wrote the label. */
function waitingOf(root: string): Waiting[] {
    if (!existsSync(join(root, "work"))) return [];
    return readRecords(root).flatMap(([stem, text]) => {
        const fields = parse(text)?.fields ?? {};
        const labels = Array.isArray(fields["labels"]) ? fields["labels"] : [];
        if (
            !labels.includes(WAITING_FOUNDER) ||
            !["open", "in-progress"].includes(String(fields["state"]))
        )
            return [];
        let written = "";
        try {
            written = capture("git", [
                "-C",
                root,
                "log",
                "-1",
                "--format=%aI",
                "-G",
                WAITING_FOUNDER,
                "--",
                `work/${stem}.md`,
            ]).trim();
        } catch {
            written = "";
        }
        const since = Date.parse(
            written === "" ? `${String(fields["created"])}T00:00:00Z` : written,
        );
        return Number.isNaN(since) ? [] : [{ stem, since }];
    });
}

await main(() => {
    const { values } = parseArgs({
        options: {
            root: {
                type: "string",
                default: process.env["MISE_PROJECT_ROOT"] || process.cwd(),
            },
            today: { type: "string" },
            here: { type: "string", default: "cocreiamo" },
            write: { type: "string" },
            alarms: { type: "boolean", default: false },
            input: { type: "string" },
        },
    });
    const root = resolve(values.root);
    const today = values.today ?? new Date().toISOString().slice(0, 10);
    if (dayOf(today) === null)
        throw new Error(
            `flow:report: --today is a date yyyy-mm-dd, not ${today}`,
        );
    const now =
        values.today === undefined
            ? Date.now()
            : Date.parse(`${today}T23:59:59Z`);

    const series = values.write === undefined ? null : join(root, values.write);
    let existing =
        series !== null && existsSync(series)
            ? readFileSync(series, "utf8")
            : "";
    const lines: string[] = [];
    for (const [name, repository] of Object.entries(flow.repositories)) {
        const read = readRepository(name, repository, values.input);
        const measures = measure(
            read,
            repository,
            name === values.here ? waitingOf(root) : null,
            now,
            flow.window_days,
        );
        lines.push(flowLine(today, name, measures, flow.targets));
        const added = flowLines(existing, today, name, measures, flow.targets);
        if (series !== null && added.length > 0) {
            mkdirSync(dirname(series), { recursive: true });
            const prefix =
                existing === "" || existing.endsWith("\n") ? "" : "\n";
            appendFileSync(series, `${prefix}${added.join("\n")}\n`);
            existing = readFileSync(series, "utf8");
        }
    }
    console.log(lines.join("\n"));
    const summary = process.env["GITHUB_STEP_SUMMARY"];
    if (summary !== undefined && summary !== "")
        appendFileSync(summary, `${lines.map((l) => `- ${l}`).join("\n")}\n`);

    if (values.alarms && series !== null) {
        const rows = parseFlow(existing);
        const open = new Set(
            readRecords(root).flatMap(([, text]) => {
                const fields = parse(text)?.fields ?? {};
                return ["open", "in-progress"].includes(
                    String(fields["state"]),
                ) && typeof fields["source"] === "string"
                    ? [fields["source"]]
                    : [];
            }),
        );
        for (const [stem, text] of alarms(
            missedRunning(rows, today, flow.alarm_after_days),
            rows,
            today,
            flow.alarm_after_days,
            open,
        )) {
            writeFileSync(join(root, "work", `${stem}.md`), text);
            console.log(`flow:report: wrote work/${stem}.md`);
        }
    }
});

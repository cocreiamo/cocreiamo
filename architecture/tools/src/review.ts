// The monthly review of the processes and of the risks, prepared as a work record
// (requirement theMonthlyReviewIsPreparedByAScheduledJob). It reads what the repository already holds
// and writes one work record that the copilot brings to the founder in chat. A month that already
// has a record (its `source` is `review:<yyyy-mm>`) gets no second one. Each part of the text is a
// function of its inputs.
import {
    parseYamlText,
    splitFrontMatter,
} from "../../../shared/core/src/index.ts";

export const AUTHOR = "architecture / monthly-review (script)";
const OPEN_STATES = ["open", "in-progress"];
const GAP = /\bgap\b/i;

export type Fields = Record<string, unknown>;
export type Row = Record<string, string>;
/** A record of a directory: the file name without its extension, and its text. */
export type Stored = readonly [stem: string, text: string];

export const monthOf = (today: string): string => today.slice(0, 7);
export const sourceOf = (month: string): string => `review:${month}`;

/** The front matter of a record as fields; empty when there is none. */
export function readFields(text: string): Fields {
    try {
        const parsed = parseYamlText(
            "record",
            splitFrontMatter("record", text).front,
        );
        return parsed !== null && typeof parsed === "object"
            ? (parsed as Fields)
            : {};
    } catch {
        return {};
    }
}

export function latestMeasures(
    rows: readonly Row[],
    limit = 7,
): [string, string, string][] {
    const last = new Map<string, [string, string]>();
    for (const row of rows)
        last.set(row["measure"] ?? "", [row["week"] ?? "", row["value"] ?? ""]);
    return [...last]
        .toSorted(([a], [b]) => a.localeCompare(b))
        .map(([m, [w, v]]): [string, string, string] => [m, w, v])
        .slice(0, limit);
}

export function measuresText(rows: readonly Row[]): string {
    const latest = latestMeasures(rows);
    if (latest.length === 0) return "No measure is in the series yet.";
    return latest.map(([m, w, v]) => `- ${m}: ${v} (week ${w})`).join("\n");
}

/** [id, title] of the risk records whose state is open. */
export function openRisks(risks: readonly Stored[]): [string, string][] {
    const found: [string, string][] = [];
    for (const [stem, text] of risks) {
        const fields = readFields(text);
        if (fields["state"] === "open")
            found.push([
                stem,
                typeof fields["title"] === "string" ? fields["title"] : stem,
            ]);
    }
    return found;
}

/** [open gap records, count of open records, count of future records]. */
export function workSummary(
    records: readonly Stored[],
): [string[], number, number] {
    const gaps: string[] = [];
    let opened = 0;
    let future = 0;
    for (const [stem, text] of records) {
        const state = readFields(text)["state"];
        if (typeof state === "string" && OPEN_STATES.includes(state)) {
            opened += 1;
            if (GAP.test(stem)) gaps.push(stem);
        } else if (state === "future") future += 1;
    }
    return [gaps, opened, future];
}

/** The stems of the records created in `month` whose type is one of `kinds`. */
export function ofTheMonth(
    records: readonly Stored[],
    month: string,
    kinds: readonly string[],
): string[] {
    return records
        .filter(([, text]) => {
            const fields = readFields(text);
            return (
                String(fields["created"] ?? "").startsWith(month) &&
                kinds.includes(String(fields["type"]))
            );
        })
        .map(([stem]) => stem);
}

export const decisionsOf = (
    names: readonly string[],
    month: string,
): string[] => names.filter((name) => name.startsWith(month));

const lines = (items: readonly string[], empty: string): string =>
    items.length > 0 ? items.map((item) => `- ${item}`).join("\n") : empty;

export function reviewText(
    month: string,
    rows: readonly Row[],
    risks: readonly [string, string][],
    records: readonly Stored[],
    decisions: readonly string[],
    flow: readonly Row[] = [],
): string {
    const [gaps, opened, future] = workSummary(records);
    const incidents = ofTheMonth(records, month, [
        "incident",
        "problem-report",
    ]);
    const intro =
        `Review of the processes and of the risks for ${month}, prepared from what the ` +
        "repository holds. The copilot brings it to the founder in chat; the founder " +
        "judges, and what does not fit becomes a decision or a work item (risks/README.md).";
    const measures = `### Measures of the way of working\n\n${measuresText(rows)}`;
    const flowPart = `### Flow of the pull requests\n\n${flowText(flow, month)}`;
    const riskPart =
        `### Open risks (${risks.length})\n\n` +
        lines(
            risks.map(([s, t]) => `${s}: ${t}`),
            "No risk is open.",
        );
    const workPart =
        `### Gaps and work waiting\n\n${opened} records are open or in progress and ` +
        `${future} are future.\n\n` +
        lines(gaps, "No open record names a gap.");
    const changes =
        "### Changes of the month\n\nDecisions:\n\n" +
        lines(decisions, "No decision was recorded.") +
        "\n\nIncidents and problem reports opened:\n\n" +
        lines(incidents, "None was opened.");
    const acceptance =
        "Acceptance: the founder has read the review in chat, and the Review section of " +
        "each risk it touches is dated.";
    return [
        intro,
        measures,
        flowPart,
        riskPart,
        workPart,
        changes,
        acceptance,
    ].join("\n\n");
}

/** The records that already carry the source of `month`: more than one is a violation. */
export function recordsOfTheMonth(
    records: readonly Stored[],
    month: string,
): string[] {
    return records
        .filter(
            ([, text]) =>
                String(readFields(text)["source"] ?? "") === sourceOf(month),
        )
        .map(([stem]) => stem);
}

/** A lower-case slug of a title, cut at a word boundary. */
export function titleSlug(title: string, limit = 60): string {
    let slug = title
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, "-")
        .replace(/^-+|-+$/g, "");
    if (slug.length > limit) slug = slug.slice(0, limit).replace(/-[^-]*$/, "");
    return slug === "" ? "item" : slug;
}

/** The text of a new open work item, with the sections the record check requires. */
export function recordText(input: {
    owner: string;
    author: string;
    created: string;
    title: string;
    description: string;
    source: string;
    reason: string;
    note: string;
}): string {
    const head = [
        "---",
        "type: work-item",
        "state: open",
        `owner: ${input.owner}`,
        `author: ${input.author}`,
        `created: "${input.created}"`,
        "priority: normal",
        "satisfies: none",
        `satisfies-reason: ${JSON.stringify(input.reason)}`,
        `source: ${JSON.stringify(input.source)}`,
        "links: []",
        "touches: []",
        "---",
        "",
        `# ${input.title}`,
        "",
    ];
    const body = [
        "## Description",
        "",
        input.description.trim(),
        "",
        "## Log",
        "",
        `- ${input.created}T00:00Z ${input.note}`,
    ];
    return `${[...head, ...body].join("\n")}\n`;
}

/** [stem, text] of the record to write, or undefined when the month has its record. */
export function recordFor(
    today: string,
    rows: readonly Row[],
    risks: readonly [string, string][],
    records: readonly Stored[],
    decisions: readonly string[],
    flow: readonly Row[] = [],
): Stored | undefined {
    const month = monthOf(today);
    if (recordsOfTheMonth(records, month).length > 0) return undefined;
    const title = `Review of the processes and of the risks, ${month}`;
    const text = recordText({
        owner: "founder",
        author: AUTHOR,
        created: today,
        title,
        description: reviewText(month, rows, risks, records, decisions, flow),
        source: sourceOf(month),
        reason: "the review is held in chat and judged by the founder; it changes no file",
        note: "prepared by the monthly review job",
    });
    return [`${today}-${titleSlug(title)}`, text];
}

const middle = (values: readonly number[]): number | null => {
    if (values.length === 0) return null;
    const ordered = values.toSorted((a, b) => a - b);
    return ordered[Math.ceil(ordered.length / 2) - 1] ?? null;
};

/** The flow of the month (architecture/metrics/flow.csv): per repository and measure with a target, the median of the daily values and the days the target was missed. */
export function flowText(rows: readonly Row[], month: string): string {
    const groups = new Map<string, Row[]>();
    for (const row of rows) {
        if (
            !(row["day"] ?? "").startsWith(month) ||
            (row["target"] ?? "") === ""
        )
            continue;
        const key = `${row["repository"] ?? ""} ${row["measure"] ?? ""}`;
        groups.set(key, [...(groups.get(key) ?? []), row]);
    }
    if (groups.size === 0)
        return "No day of the month is in the flow series yet.";
    return [...groups]
        .toSorted(([a], [b]) => a.localeCompare(b))
        .map(([key, of]) => {
            const values = of.flatMap((r) =>
                (r["value"] ?? "") === "" ? [] : [Number(r["value"])],
            );
            const median = middle(values);
            const missed = of.filter((r) => r["met"] === "no").length;
            return `- ${key}: median ${median === null ? "n/a" : String(median)} (target ${of[0]?.["target"] ?? ""}), missed on ${String(missed)} of ${String(of.length)} days`;
        })
        .join("\n");
}

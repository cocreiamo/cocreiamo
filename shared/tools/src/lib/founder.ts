// The founder's preflight: everything only the founder can do, each with the one command that does it
// (requirement theFounderPreflightListsEveryStepOnlyTheFounderCanTake). The command gathers the facts
// (gcloud, the bootstrap plan, the runs waiting for an approval, the work records) and hands them here.
import { parse, type RecordText } from "../../../core/src/work.ts";

export const BROWSER_STEP = "founder-browser";
export { WAITING_FOUNDER } from "./flow.ts";
import { WAITING_FOUNDER } from "./flow.ts";

export type Kind =
    "sign-in" | "bootstrap" | "approval" | "decision" | "browser";

export interface Item {
    readonly kind: Kind;
    readonly what: string;
    readonly command: string;
}

/** What the command gathered. A fact it could not read is `unknown`, never assumed fine. */
export interface Gathered {
    /** Whether `gcloud auth print-access-token` gave a token under the configuration of the organization. */
    readonly gcloud: "signed-in" | "expired";
    /** The exit code of the bootstrap plan with `-detailed-exitcode`: 0 nothing to do, 2 changes; null when not run. */
    readonly bootstrapPlan: number | null;
    /** The runs waiting for an Environment's approval: repository, run id, workflow name. */
    readonly approvals: readonly {
        readonly repository: string;
        readonly id: number;
        readonly workflow: string;
    }[];
    /** The work records of each monorepo checked out here, by its folder. */
    readonly records: readonly {
        readonly folder: string;
        readonly records: readonly RecordText[];
    }[];
}

function labels(text: string): {
    labels: string[];
    links: string[];
    state: string;
    title: string;
} {
    const parsed = parse(text);
    const fields = parsed?.fields ?? {};
    const asList = (value: unknown): string[] =>
        Array.isArray(value)
            ? value.filter((v): v is string => typeof v === "string")
            : [];
    const heading = /^# (.+)$/m.exec(parsed?.body ?? "")?.[1];
    return {
        labels: asList(fields["labels"]),
        links: asList(fields["links"]),
        state: typeof fields["state"] === "string" ? fields["state"] : "",
        title:
            heading ??
            (typeof fields["title"] === "string" ? fields["title"] : ""),
    };
}

const OPEN = new Set(["open", "in-progress"]);

/** The list of the preflight, in the order the founder takes it: sign in first, since the rest may need it. */
export function preflight(gathered: Gathered): Item[] {
    const items: Item[] = [];
    if (gathered.gcloud === "expired")
        items.push({
            kind: "sign-in",
            what: "the Google Cloud sign-in of the configuration cocreiamo is expired",
            command: "gcloud auth login --update-adc",
        });
    if (gathered.bootstrapPlan === 2)
        items.push({
            kind: "bootstrap",
            what: "the bootstrap plan is not empty: read it, then apply it",
            command:
                "mise run //infrastructure:bootstrap -- plan && mise run //infrastructure:bootstrap -- apply",
        });
    else if (gathered.bootstrapPlan !== null && gathered.bootstrapPlan !== 0)
        items.push({
            kind: "bootstrap",
            what: `the bootstrap plan failed (exit ${String(gathered.bootstrapPlan)}): run it and read the error`,
            command: "mise run //infrastructure:bootstrap -- plan",
        });
    for (const run of gathered.approvals)
        items.push({
            kind: "approval",
            what: `${run.repository}: the run ${String(run.id)} of ${run.workflow} waits for an approval`,
            command: `gh run view ${String(run.id)} -R ${run.repository} --web`,
        });
    for (const { folder, records } of gathered.records)
        for (const [stem, text] of records) {
            const record = labels(text);
            if (!OPEN.has(record.state)) continue;
            const file = `${folder}/work/${stem}.md`;
            if (record.labels.includes(WAITING_FOUNDER))
                items.push({
                    kind: "decision",
                    what: `a decision waits: ${record.title || stem}`,
                    command: `the copilot brings it in chat (${file})`,
                });
            if (record.labels.includes(BROWSER_STEP)) {
                const page = record.links.find((link) =>
                    link.startsWith("https://"),
                );
                items.push({
                    kind: "browser",
                    what: `a step in the browser: ${record.title || stem}`,
                    command:
                        page === undefined
                            ? `the record holds no https link: ${file}`
                            : `xdg-open ${page}`,
                });
            }
        }
    return items;
}

/** The list as numbered lines, or the one line that says there is nothing. */
export function render(items: readonly Item[]): string {
    if (items.length === 0)
        return "founder preflight: nothing waits on the founder.\n";
    return `${items.map((item, i) => `${String(i + 1)}. [${item.kind}] ${item.what}\n   ${item.command}`).join("\n")}\n`;
}

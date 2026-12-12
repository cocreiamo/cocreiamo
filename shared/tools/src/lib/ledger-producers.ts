// The producers of the metering ledger: for each source, the mapping of its answer to the records of a
// day (pure, tested), and the read of the source (fetch only; no program is started here). Each source
// is named, with its documentation, in shared/facts/ledger.cue.
import { facts, FileError } from "../../../core/src/index.ts";
import type { Outcome, Usage } from "./ledger.ts";

const ORGANIZATION = facts.ledger.organizationTenant;

/** An identifier of a node: lower case, no spaces, at most 128 characters. */
export function identifierOf(...segments: readonly string[]): string {
    return segments
        .map((s) =>
            s
                .toLowerCase()
                .replace(/[^a-z0-9._:@-]+/g, "-")
                .replace(/^-+|-+$/g, ""),
        )
        .join("/")
        .slice(0, 128);
}

function decimal(value: number): string {
    if (!Number.isFinite(value) || value < 0)
        throw new FileError(
            "producer",
            "quantity",
            `${String(value)} is not a non-negative number`,
        );
    return value.toFixed(9).replace(/\.?0+$/, "") || "0";
}

function startOf(day: string): string {
    return `${day}T00:00:00Z`;
}

function usage(day: string, node: string, rest: Partial<Usage>): Usage {
    return {
        timestamp: startOf(day),
        actor_id: rest.actor_id ?? "ledger",
        tenant_id: rest.tenant_id ?? ORGANIZATION,
        billing_tenant: rest.billing_tenant ?? ORGANIZATION,
        node,
        model: rest.model ?? null,
        tokens_in: rest.tokens_in ?? null,
        tokens_out: rest.tokens_out ?? null,
        quantity: rest.quantity ?? null,
        unit: rest.unit ?? null,
        cost: rest.cost ?? null,
        currency: rest.currency ?? null,
        outcome: rest.outcome ?? "ok",
    };
}

// GitHub Actions --------------------------------------------------------------------------------

/** An item of the organization's usage report (https://docs.github.com/en/rest/billing/usage). */
export interface GithubUsageItem {
    readonly date: string;
    readonly product: string;
    readonly sku: string;
    readonly quantity: number;
    readonly unitType: string;
    readonly netAmount: number;
    readonly repositoryName?: string;
}

/** The cost of Actions per repository and SKU for the day, from the usage report. */
export function githubUsageRecords(
    day: string,
    items: readonly GithubUsageItem[],
): Usage[] {
    return items
        .filter(
            (i) =>
                i.product.toLowerCase() === "actions" && i.date.startsWith(day),
        )
        .map((i) =>
            usage(
                day,
                identifierOf(
                    "github-actions",
                    i.repositoryName?.split("/").pop() ?? "organization",
                    i.sku,
                ),
                {
                    actor_id: "github-actions",
                    ...(i.unitType.toLowerCase() === "minutes"
                        ? {
                              quantity: decimal(i.quantity),
                              unit: "minutes" as const,
                          }
                        : {}),
                    cost: decimal(i.netAmount),
                    currency: "USD",
                },
            ),
        );
}

/** A run of a workflow with its duration (https://docs.github.com/en/rest/actions/workflow-runs). */
export interface WorkflowRun {
    readonly repository: string;
    readonly path: string;
    readonly conclusion: string | null;
    readonly durationMs: number;
}

export function outcomeOfConclusion(conclusion: string | null): Outcome {
    switch (conclusion) {
        case "success":
        case "neutral":
        case "skipped":
            return "ok";
        case "timed_out":
            return "timeout";
        case "action_required":
        case "startup_failure":
            return "refused";
        default:
            return "error";
    }
}

/** The minutes of each workflow of each repository for the day, by outcome; the cost is in the usage report. */
export function workflowRecords(
    day: string,
    runs: readonly WorkflowRun[],
): Usage[] {
    const totals = new Map<
        string,
        { node: string; outcome: Outcome; ms: number }
    >();
    for (const run of runs) {
        const file = run.path.split("/").pop() ?? run.path;
        const node = identifierOf(
            "github-actions",
            run.repository,
            file.replace(/\.ya?ml$/, ""),
        );
        const outcome = outcomeOfConclusion(run.conclusion);
        const key = `${node} ${outcome}`;
        const total = totals.get(key) ?? { node, outcome, ms: 0 };
        total.ms += run.durationMs;
        totals.set(key, total);
    }
    return [...totals.values()].map((t) =>
        usage(day, t.node, {
            actor_id: "github-actions",
            quantity: decimal(t.ms / 60_000),
            unit: "minutes",
            outcome: t.outcome,
        }),
    );
}

// Cloudflare ------------------------------------------------------------------------------------

/** What the GraphQL analytics answer for an account and a day (https://developers.cloudflare.com/analytics/graphql-api/). */
export interface CloudflareDay {
    readonly workers: readonly {
        readonly scriptName: string;
        readonly requests: number;
        readonly cpuTimeUs: number;
    }[];
    readonly r2Operations: readonly {
        readonly bucketName: string;
        readonly actionType: string;
        readonly requests: number;
    }[];
    readonly r2Storage: readonly {
        readonly bucketName: string;
        readonly payloadSize: number;
        readonly metadataSize: number;
    }[];
}

const PRICES = facts.ledger.prices.cloudflare;

function priced(unitPrice: string, quantity: number): string {
    return decimal(Number(unitPrice) * quantity);
}

function daysInMonth(day: string): number {
    const [y, m] = day.split("-").map(Number) as [number, number];
    return new Date(Date.UTC(y, m, 0)).getUTCDate();
}

/** The usage of each Worker and bucket for the day, priced at list price before the plan's allowance. */
export function cloudflareRecords(day: string, data: CloudflareDay): Usage[] {
    const records: Usage[] = [];
    const per = PRICES.perUnit;
    const money = { currency: PRICES.currency };
    for (const w of data.workers) {
        records.push(
            usage(day, identifierOf("workers", w.scriptName, "requests"), {
                quantity: decimal(w.requests),
                unit: "requests",
                cost: priced(per["workers/requests"], w.requests),
                ...money,
            }),
            usage(day, identifierOf("workers", w.scriptName, "cpu"), {
                quantity: decimal(w.cpuTimeUs / 1000),
                unit: "cpu-milliseconds",
                cost: priced(
                    per["workers/cpu-milliseconds"],
                    w.cpuTimeUs / 1000,
                ),
                ...money,
            }),
        );
    }
    const classA: ReadonlySet<string> = new Set(PRICES.r2ClassA);
    const classB: ReadonlySet<string> = new Set(PRICES.r2ClassB);
    const operations = new Map<string, number>();
    for (const op of data.r2Operations) {
        const cls = classA.has(op.actionType)
            ? "class-a"
            : classB.has(op.actionType)
              ? "class-b"
              : "free";
        const key = `${op.bucketName} ${cls}`;
        operations.set(key, (operations.get(key) ?? 0) + op.requests);
    }
    for (const [key, count] of operations) {
        const [bucket = "", cls = ""] = key.split(" ");
        records.push(
            usage(day, identifierOf("r2", bucket, `${cls}-operations`), {
                quantity: decimal(count),
                unit: "operations",
                cost:
                    cls === "class-a"
                        ? priced(per["r2/class-a-operations"], count)
                        : cls === "class-b"
                          ? priced(per["r2/class-b-operations"], count)
                          : "0",
                ...money,
            }),
        );
    }
    for (const s of data.r2Storage) {
        const gbMonths =
            (s.payloadSize + s.metadataSize) / 1e9 / daysInMonth(day);
        records.push(
            usage(day, identifierOf("r2", s.bucketName, "storage"), {
                quantity: decimal(gbMonths),
                unit: "gigabyte-months",
                cost: priced(per["r2/gigabyte-months"], gbMonths),
                ...money,
            }),
        );
    }
    return records;
}

export const CLOUDFLARE_QUERY = `query Ledger($account: string!, $start: Time!, $end: Time!, $date: Date!) {
  viewer { accounts(filter: { accountTag: $account }) {
    workersInvocationsAdaptive(limit: 10000, filter: { datetime_geq: $start, datetime_lt: $end }) {
      sum { requests cpuTimeUs } dimensions { scriptName } }
    r2OperationsAdaptiveGroups(limit: 10000, filter: { datetime_geq: $start, datetime_lt: $end }) {
      sum { requests } dimensions { bucketName actionType } }
    r2StorageAdaptiveGroups(limit: 10000, filter: { date: $date }) {
      max { payloadSize metadataSize } dimensions { bucketName } }
  } }
}`;

// Google Cloud ----------------------------------------------------------------------------------

/** A row of the billing export, grouped by project and service for the day. */
export interface GoogleCostRow {
    readonly projectId: string;
    readonly service: string;
    readonly cost: number;
    readonly currency: string;
    /** The label billing-tenant of the project, when it has one. */
    readonly billingTenant: string | null;
}

/** The cost of each project and service; a project without its label is the organization's, by name. */
export function googleRecords(
    day: string,
    rows: readonly GoogleCostRow[],
): Usage[] {
    return rows.map((r) => {
        if (r.currency !== "EUR" && r.currency !== "USD")
            throw new FileError(
                "billing export",
                "currency",
                `${r.currency} is not a currency of the ledger`,
            );
        const tenant = r.billingTenant ?? ORGANIZATION;
        return usage(
            day,
            identifierOf("google-cloud", r.projectId, r.service),
            {
                actor_id: "google-cloud",
                tenant_id: tenant,
                billing_tenant: tenant,
                cost: decimal(r.cost),
                currency: r.currency,
            },
        );
    });
}

// Claude ----------------------------------------------------------------------------------------

/** A result of the messages usage report, grouped by model (https://docs.claude.com/en/api/usage-cost-api). */
export interface ClaudeUsage {
    readonly model: string;
    readonly inputTokens: number;
    readonly outputTokens: number;
}

export function claudeRecords(
    day: string,
    results: readonly ClaudeUsage[],
): Usage[] {
    return results.map((r) =>
        usage(day, identifierOf("claude", "messages"), {
            actor_id: "claude",
            model: identifierOf(r.model),
            tokens_in: r.inputTokens,
            tokens_out: r.outputTokens,
            quantity: decimal(r.inputTokens + r.outputTokens),
            unit: "tokens",
        }),
    );
}

// Reading the sources ---------------------------------------------------------------------------

async function json(
    url: string,
    init: RequestInit,
    what: string,
): Promise<unknown> {
    const response = await fetch(url, init);
    if (!response.ok)
        throw new FileError(
            what,
            url,
            `answered ${String(response.status)} ${await response.text()}`,
        );
    return response.json();
}

/** The usage report of the organization for the day, and the runs of every repository the token reaches. */
export async function readGithub(
    day: string,
    organization: string,
    token: string,
): Promise<{ items: GithubUsageItem[]; runs: WorkflowRun[] }> {
    const headers = {
        Authorization: `Bearer ${token}`,
        Accept: "application/vnd.github+json",
        "X-GitHub-Api-Version": "2022-11-28",
    };
    const [y, m, d] = day.split("-").map(Number) as [number, number, number];
    const report = (await json(
        `https://api.github.com/organizations/${organization}/settings/billing/usage?year=${String(y)}&month=${String(m)}&day=${String(d)}`,
        { headers },
        "GitHub usage report",
    )) as { usageItems?: GithubUsageItem[] };
    const repositories = (await json(
        `https://api.github.com/orgs/${organization}/repos?per_page=100`,
        { headers },
        "GitHub repositories",
    )) as { name: string }[];
    const runs: WorkflowRun[] = [];
    for (const repository of repositories) {
        for (let page = 1; ; page++) {
            const listed = (await json(
                `https://api.github.com/repos/${organization}/${repository.name}/actions/runs?created=${day}&per_page=100&page=${String(page)}`,
                { headers },
                "GitHub workflow runs",
            )) as {
                workflow_runs: {
                    id: number;
                    path: string;
                    conclusion: string | null;
                }[];
            };
            for (const run of listed.workflow_runs) {
                const timing = (await json(
                    `https://api.github.com/repos/${organization}/${repository.name}/actions/runs/${String(run.id)}/timing`,
                    { headers },
                    "GitHub run timing",
                )) as { run_duration_ms?: number };
                runs.push({
                    repository: repository.name,
                    path: run.path,
                    conclusion: run.conclusion,
                    durationMs: timing.run_duration_ms ?? 0,
                });
            }
            if (listed.workflow_runs.length < 100) break;
        }
    }
    return { items: report.usageItems ?? [], runs };
}

/** The analytics of the account for the day. */
export async function readCloudflare(
    day: string,
    account: string,
    token: string,
): Promise<CloudflareDay> {
    const next = new Date(`${day}T00:00:00Z`);
    next.setUTCDate(next.getUTCDate() + 1);
    const answer = (await json(
        "https://api.cloudflare.com/client/v4/graphql",
        {
            method: "POST",
            headers: {
                Authorization: `Bearer ${token}`,
                "Content-Type": "application/json",
            },
            body: JSON.stringify({
                query: CLOUDFLARE_QUERY,
                variables: {
                    account,
                    start: `${day}T00:00:00Z`,
                    end: next.toISOString().replace(/\.000Z$/, "Z"),
                    date: day,
                },
            }),
        },
        "Cloudflare analytics",
    )) as {
        errors?: { message: string }[] | null;
        data?: {
            viewer: {
                accounts: {
                    workersInvocationsAdaptive: {
                        sum: { requests: number; cpuTimeUs: number };
                        dimensions: { scriptName: string };
                    }[];
                    r2OperationsAdaptiveGroups: {
                        sum: { requests: number };
                        dimensions: { bucketName: string; actionType: string };
                    }[];
                    r2StorageAdaptiveGroups: {
                        max: { payloadSize: number; metadataSize: number };
                        dimensions: { bucketName: string };
                    }[];
                }[];
            };
        };
    };
    const [first] = answer.errors ?? [];
    if (first !== undefined)
        throw new FileError("Cloudflare analytics", "errors", first.message);
    const [accountData] = answer.data?.viewer.accounts ?? [];
    if (accountData === undefined)
        throw new FileError(
            "Cloudflare analytics",
            "accounts",
            "the token does not reach the account",
        );
    return {
        workers: accountData.workersInvocationsAdaptive.map((w) => ({
            scriptName: w.dimensions.scriptName,
            ...w.sum,
        })),
        r2Operations: accountData.r2OperationsAdaptiveGroups.map((o) => ({
            ...o.dimensions,
            requests: o.sum.requests,
        })),
        r2Storage: accountData.r2StorageAdaptiveGroups.map((s) => ({
            bucketName: s.dimensions.bucketName,
            ...s.max,
        })),
    };
}

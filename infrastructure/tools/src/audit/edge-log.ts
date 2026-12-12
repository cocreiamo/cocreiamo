// The audit log of the account of the edge platform, read through its API (requirement
// `edgeAuditLogIsReadDailyThroughTheApi`). The token is `CLOUDFLARE_API_TOKEN`, the one of the
// pipeline that only reads; it is never printed. The entries name people and addresses, so they go
// only to the output file, which the task encrypts; what is printed is the number of entries of
// each kind of action.
import { mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { type Context, finish, refuse } from "../pipeline/context.ts";
import { credentials, outOf, seal, signIn } from "../pipeline/lib.ts";

export const API = "https://api.cloudflare.com/client/v4";
export const PER_PAGE = 1000;
export const MAX_PAGES = 50;

/** A refusal of the platform, which names no value. */
export class Refused extends Error {}

export type Answer = unknown;
/** Reads one path of the API and gives the decoded answer. */
export type Call = (path: string) => Promise<Answer>;

/** The result of an answer of the API, or a refusal that names no value. */
export function resultOf(answer: Answer): unknown {
    if (
        answer === null ||
        typeof answer !== "object" ||
        (answer as { success?: unknown }).success !== true
    )
        throw new Refused("the platform refused the call");
    return (answer as { result?: unknown }).result;
}

export function entriesOf(answer: Answer): unknown[] {
    const result = resultOf(answer);
    if (!Array.isArray(result))
        throw new Refused("the audit log is not a list");
    return result;
}

/** The number of entries of each kind of action, which holds no name and no address. */
export function summary(entries: readonly unknown[]): Record<string, number> {
    const kinds = new Map<string, number>();
    for (const entry of entries) {
        const action =
            entry !== null && typeof entry === "object"
                ? (entry as { action?: { type?: unknown } | null }).action
                : null;
        const kind =
            action !== null && action !== undefined && action.type !== undefined
                ? String(action.type)
                : "unknown";
        kinds.set(kind, (kinds.get(kind) ?? 0) + 1);
    }
    return Object.fromEntries(
        [...kinds].toSorted(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0)),
    );
}

export interface Paging {
    readonly perPage: number;
    readonly maxPages: number;
}

export async function readEntries(
    call: Call,
    hours: number,
    now: Date,
    paging: Paging = { perPage: PER_PAGE, maxPages: MAX_PAGES },
): Promise<unknown[]> {
    const accounts = resultOf(await call("/accounts")) as { id: string }[];
    const account = accounts[0]?.id;
    if (account === undefined)
        throw new Refused("the platform gave no account");
    const since = new Date(now.getTime() - hours * 3_600_000)
        .toISOString()
        .replace(/\.\d+Z$/, "Z");
    const found: unknown[] = [];
    for (let page = 1; page <= paging.maxPages; page++) {
        const batch = entriesOf(
            await call(
                `/accounts/${account}/audit_logs?since=${since}&per_page=${String(paging.perPage)}&page=${String(page)}`,
            ),
        );
        found.push(...batch);
        if (batch.length < paging.perPage) return found;
    }
    throw new Refused(
        "the audit log of the day holds more pages than the limit",
    );
}

/** The caller of the API with a token: a failure to answer names the path and never the token. */
export function apiCall(token: string, fetcher: typeof fetch): Call {
    return async (path) => {
        try {
            const response = await fetcher(`${API}${path}`, {
                headers: { Authorization: `Bearer ${token}` },
                signal: AbortSignal.timeout(30_000),
            });
            return (await response.json()) as Answer;
        } catch {
            throw new Refused(`GET ${path.split("?")[0] ?? path}: no answer`);
        }
    };
}

export interface EdgeLogOptions {
    readonly output: string;
    readonly hours: number;
}

/** Reads the log into `options.output`; prints the count of each kind. Returns the exit code. */
export async function runEdgeLog(
    context: Context,
    options: EdgeLogOptions,
    call?: Call,
    paging?: Paging,
): Promise<number> {
    const token = context.env["CLOUDFLARE_API_TOKEN"] ?? "";
    if (token === "") {
        context.err("edge_log: no token among the credentials");
        return 1;
    }
    let entries: unknown[];
    try {
        entries = await readEntries(
            call ?? apiCall(token, context.fetch),
            options.hours,
            context.now(),
            paging,
        );
    } catch (fault) {
        if (!(fault instanceof Refused)) throw fault;
        context.err(`edge_log: ${fault.message}`);
        return 1;
    }
    writeFileSync(
        options.output,
        entries.map((e) => `${JSON.stringify(e)}\n`).join(""),
    );
    context.out(
        `the audit log of the last ${String(options.hours)} hours holds ${String(entries.length)} entries`,
    );
    for (const [kind, count] of Object.entries(summary(entries)))
        context.out(`  ${kind}: ${String(count)}`);
    return 0;
}

/**
 * The task: read the log of the day with the token that only reads, keep it only encrypted, and
 * add the encrypted file to the archive, one object a day that cannot be replaced: the role of the writer
 * creates but neither reads nor deletes, so a second copy of the day is refused by the bucket, and a
 * copy that reads the destination first would be refused too.
 */
export function fetchEdgeLog(context: Context): Promise<number> {
    return finish(context, async () => {
        signIn(context);
        credentials(context, "plan");
        const out = outOf(context);
        mkdirSync(join(out, "log"), { recursive: true });
        const code = await runEdgeLog(context, {
            output: join(out, "log", "edge-audit.log"),
            hours: 26,
        });
        if (code !== 0) return code;
        seal(context, "edge-audit");
        // The durable copy, still encrypted: the bucket of bootstrap/audit-log.tf keeps it 400 days in Europe.
        const day = context.now().toISOString().slice(0, 10);
        const copied = context.exec("gcloud", [
            "storage",
            "cp",
            join(out, "artifact", "edge-audit.log.enc.json"),
            `gs://${ARCHIVE_BUCKET}/edge/${day}.log.enc.json`,
        ]);
        if (copied.status !== 0) {
            context.err(copied.stderr.trim());
            refuse(copied.status, "the encrypted log could not be archived");
        }
        return 0;
    });
}

/** The bucket that keeps the encrypted log (bootstrap/audit-log.tf). */
export const ARCHIVE_BUCKET = "cocreiamo-audit-archive";

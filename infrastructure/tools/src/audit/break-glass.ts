// Every use of the break-glass of the owners becomes a work record (requirement
// everyUseOfTheBreakGlassOpensAWorkRecord): a bypass of the rule of a main branch (the rule suites of each
// repository), a branch rule overridden or a ruleset changed by someone other than the pipeline (the audit log
// of the organization), and a grant of the cloud's access manager (the log bucket of the audit). A source that
// cannot be read fails the run: a question not answered is never read as "nothing happened". The record names
// what and when, never who or why; the justification of a grant is read in the log of the platform.
import { mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { names } from "../generated/names.ts";
import { type Context, finish, writeOutput } from "../pipeline/context.ts";
import { credentials, githubToken, signIn } from "../pipeline/lib.ts";

export const REPOSITORIES = [
    names.workerRepository,
    names.privateRepository,
] as const;
export const AUDIT_ACTIONS = [
    "protected_branch.policy_override",
    "repository_ruleset.create",
    "repository_ruleset.update",
    "repository_ruleset.destroy",
] as const;
export type AuditAction = (typeof AUDIT_ACTIONS)[number];
/** A change of a ruleset by the pipeline's own App is the apply, not a use of the break-glass. */
export const PIPELINE_ACTOR = "cocreiamo-infrastructure[bot]";
const PAM = "google.cloud.privilegedaccessmanager.v1.PrivilegedAccessManager.";
export const PAM_METHODS: Readonly<Record<string, string>> = {
    [`${PAM}CreateGrant`]: "a grant was requested",
    [`${PAM}ApproveGrant`]: "a grant was approved",
    [`${PAM}RevokeGrant`]: "a grant was revoked",
    PAMActivateGrant: "a grant became active",
};

export interface Finding {
    readonly kind: string;
    readonly when: Date;
    readonly what: string;
}

/** What the sources answered: each is a list, or the run fails naming the source. */
export interface Sources {
    readonly suites: Readonly<Record<string, unknown>>;
    readonly audit: Readonly<Record<string, unknown>>;
    readonly pam: unknown;
}

export class Unread extends Error {}

const listOf = (source: string, value: unknown): Record<string, unknown>[] => {
    if (!Array.isArray(value)) throw new Unread(`${source}: not a list`);
    return value.filter(
        (v): v is Record<string, unknown> =>
            v !== null && typeof v === "object",
    );
};
const text = (value: unknown, otherwise: string): string =>
    typeof value === "string" || typeof value === "number"
        ? String(value)
        : otherwise;
const instant = (source: string, value: unknown): Date => {
    const when =
        typeof value === "number" ? new Date(value) : new Date(text(value, ""));
    if (Number.isNaN(when.getTime()))
        throw new Unread(`${source}: an entry has no time`);
    return when;
};

export function suiteFindings(
    repository: string,
    suites: unknown,
    since: Date,
): Finding[] {
    const source = `rule suites of ${repository}`;
    return listOf(source, suites)
        .filter(
            (s) =>
                s["result"] === "bypass" || s["evaluation_result"] === "bypass",
        )
        .map((s) => ({
            kind: "a rule was bypassed",
            when: instant(source, s["pushed_at"]),
            what: `${repository}, ${text(s["ref"], "a ref")}, suite ${text(s["id"], "unnumbered")}`,
        }))
        .filter((f) => f.when >= since);
}

export function auditFindings(
    action: AuditAction,
    entries: unknown,
    since: Date,
): Finding[] {
    const source = `audit log, ${action}`;
    return listOf(source, entries)
        .filter(
            (e) =>
                action === "protected_branch.policy_override" ||
                e["actor"] !== PIPELINE_ACTOR,
        )
        .map((e) => ({
            kind:
                action === "protected_branch.policy_override"
                    ? "a branch rule was overridden"
                    : `a ruleset was changed outside the pipeline (${action})`,
            when: instant(source, e["@timestamp"]),
            what: `${text(e["repo"], "the organization")}, entry ${text(e["_document_id"], "unnumbered")}`,
        }))
        .filter((f) => f.when >= since);
}

export function pamFindings(entries: unknown, since: Date): Finding[] {
    const found: Finding[] = [];
    for (const entry of listOf("access manager log", entries)) {
        const payload = (entry["protoPayload"] ?? {}) as Record<
            string,
            unknown
        >;
        const kind = PAM_METHODS[text(payload["methodName"], "")];
        if (kind === undefined) continue;
        const when = instant("access manager log", entry["timestamp"]);
        if (when < since) continue;
        const name = /\/entitlements\/([a-z][a-z0-9-]{3,62})/.exec(
            text(payload["resourceName"], ""),
        )?.[1];
        found.push({
            kind,
            when,
            what: `entitlement ${name ?? "unnamed"}, entry ${text(entry["insertId"], "unnumbered")}`,
        });
    }
    return found;
}

/** Every use of the last `hours`, in the order they happened. */
export function collect(sources: Sources, now: Date, hours: number): Finding[] {
    const since = new Date(now.getTime() - hours * 3_600_000);
    const found = [
        ...REPOSITORIES.flatMap((r) => {
            if (!(r in sources.suites))
                throw new Unread(`rule suites of ${r}: not read`);
            return suiteFindings(r, sources.suites[r], since);
        }),
        ...AUDIT_ACTIONS.flatMap((a) => {
            if (!(a in sources.audit))
                throw new Unread(`audit log, ${a}: not read`);
            return auditFindings(a, sources.audit[a], since);
        }),
        ...pamFindings(sources.pam, since),
    ];
    return found.toSorted(
        (a, b) =>
            a.when.getTime() - b.when.getTime() || a.what.localeCompare(b.what),
    );
}

const minute = (d: Date): string => `${d.toISOString().slice(0, 16)}Z`;

/** The work record of the uses, or nothing when there is none. */
export function record(
    found: readonly Finding[],
    day: string,
    run: string,
    now: Date,
): { file: string; text: string } | undefined {
    if (found.length === 0) return undefined;
    const id = `${day}-the-break-glass-of-the-owners-was-used`;
    const lines = found
        .map(
            (f, n) =>
                `${String(n + 1)}. ${minute(f.when)}: ${f.kind}: ${f.what}.`,
        )
        .join("\n");
    return {
        file: `${id}.md`,
        text: `---
id: "${id}"
scope: infrastructure
title: "The break-glass of the owners was used on ${day}"
type: work-item
state: open
owner: platform
author: platform / break-glass-audit (none)
created: "${day}"
priority: high
satisfies: none
satisfies-reason: "an alert of the daily check of the break-glass; it satisfies no requirement"
outcome: record
---

# The break-glass of the owners was used on ${day}

## Description

The daily check of the break-glass found these uses in the last day (${run}). Each is a way out of a block that an owner took; none is wrong in itself. The record names what happened and when, never who or why.

${lines}

## Evidence

Where each is read in full: a bypass of a rule in the rule insights of the repository; a change of a ruleset in the audit log of the organization; a grant in the Logs Explorer of the cloud organization with the filter \`protoPayload.serviceName="privilegedaccessmanager.googleapis.com"\`, where the owner's justification is.

## Acceptance

Done when an owner has written in the Log, for each use, one of: a drill (architecture/runbooks/break-glass.md), a real emergency with what was repaired, or a misuse with what was done about it; and the block that the use changed is back as the code declares it.

## Log

- ${minute(now)} platform / break-glass-audit (none): opened by the daily check, ${run}.
`,
    };
}

/** A read of one source: a refusal names the source and never the answer. */
export type Read = (
    source: string,
    url: string,
    init?: RequestInit,
) => Promise<unknown>;

export function reader(
    fetcher: typeof fetch,
    headers: (url: string) => Record<string, string>,
): Read {
    return async (source, url, init = {}) => {
        let answer: Response;
        try {
            answer = await fetcher(url, {
                ...init,
                headers: {
                    ...headers(url),
                    ...(init.headers as Record<string, string> | undefined),
                },
                signal: AbortSignal.timeout(30_000),
            });
        } catch {
            throw new Unread(`${source}: no answer`);
        }
        if (!answer.ok)
            throw new Unread(`${source}: status ${String(answer.status)}`);
        return (await answer.json()) as unknown;
    };
}

export interface Where {
    readonly organization: string;
    readonly project: string;
    readonly location: string;
}

/** Reads the three sources of the last two days. */
export async function readSources(
    read: Read,
    where: Where,
    now: Date,
): Promise<Sources> {
    const suites: Record<string, unknown> = {};
    for (const repository of REPOSITORIES)
        suites[repository] = await read(
            `rule suites of ${repository}`,
            `https://api.github.com/repos/${where.organization}/${repository}/rulesets/rule-suites?rule_suite_result=bypass&time_period=day&per_page=100`,
        );
    const audit: Record<string, unknown> = {};
    for (const action of AUDIT_ACTIONS)
        audit[action] = await read(
            `audit log, ${action}`,
            `https://api.github.com/orgs/${where.organization}/audit-log?phrase=${encodeURIComponent(`action:${action}`)}&include=web&per_page=100`,
        );
    const since = new Date(now.getTime() - 48 * 3_600_000).toISOString();
    const logged = (await read(
        "access manager log",
        "https://logging.googleapis.com/v2/entries:list",
        {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({
                resourceNames: [
                    `projects/${where.project}/locations/${where.location}/buckets/audit-log/views/_AllLogs`,
                ],
                filter: `protoPayload.serviceName="privilegedaccessmanager.googleapis.com" AND timestamp>="${since}"`,
                pageSize: 1000,
            }),
        },
    )) as { entries?: unknown };
    return { suites, audit, pam: logged.entries ?? [] };
}

export interface BreakGlassOptions {
    readonly records: string;
    readonly run: string;
    readonly hours: number;
}

/**
 * The task: sign in as the pipeline's reading identity for GitHub, read the sources with the App token and the
 * federated cloud token (GOOGLE_ACCESS_TOKEN), and write the record under `records` when there is a use.
 */
export function checkBreakGlass(
    context: Context,
    options: BreakGlassOptions,
    read?: Read,
): Promise<number> {
    return finish(context, async () => {
        if (read === undefined) {
            signIn(context);
            credentials(context, "plan");
            await githubToken(context);
        }
        const github = context.env["GH_TOKEN"] ?? "";
        const cloud = context.env["GOOGLE_ACCESS_TOKEN"] ?? "";
        const reading =
            read ??
            reader(context.fetch, (url) =>
                url.startsWith("https://api.github.com/")
                    ? {
                          Authorization: `Bearer ${github}`,
                          Accept: "application/vnd.github+json",
                      }
                    : { Authorization: `Bearer ${cloud}` },
            );
        const now = context.now();
        let found: Finding[];
        try {
            found = collect(
                await readSources(
                    reading,
                    {
                        organization: "cocreiamo",
                        project: "cocreiamo-infrastructure",
                        location: "eu",
                    },
                    now,
                ),
                now,
                options.hours,
            );
        } catch (fault) {
            if (!(fault instanceof Unread)) throw fault;
            context.err(`break-glass: ${fault.message}`);
            return 1;
        }
        context.out(
            `the last ${String(options.hours)} hours hold ${String(found.length)} uses of the break-glass`,
        );
        const written = record(
            found,
            now.toISOString().slice(0, 10),
            options.run,
            now,
        );
        if (written !== undefined) {
            mkdirSync(options.records, { recursive: true });
            writeFileSync(join(options.records, written.file), written.text);
        }
        writeOutput(
            context,
            `found=${written === undefined ? "false" : "true"}`,
        );
        return 0;
    });
}

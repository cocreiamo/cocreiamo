// Every use of the break-glass of the owners becomes a work record (requirement
// everyUseOfTheBreakGlassOpensAWorkRecord). The sources are read through `gh` and `gcloud` and handed to the
// pure functions here as JSON; a source that is missing or is not what it should be fails the run: a question
// that could not be answered is never read as "nothing happened". The record names what happened, where and
// when, never who or why: the justification of a grant is read in the log of the platform.
import {
    type Context,
    finish,
    refuse,
    writeOutput,
} from "../pipeline/context.ts";
import { credentials, githubToken, signIn } from "../pipeline/lib.ts";
import { recordText } from "../../../../shared/core/src/work.ts";

export const REPOSITORIES = ["cocreiamo", "cocreiamo-private"] as const;
// A change by the pipeline's own App is the apply, not a use of the break-glass.
export const AUDIT_ACTIONS = [
    "protected_branch.policy_override",
    "repository_ruleset.create",
    "repository_ruleset.update",
    "repository_ruleset.destroy",
] as const;
export const PIPELINE_ACTOR = "cocreiamo-infrastructure[bot]";
const PAM_PREFIX =
    "google.cloud.privilegedaccessmanager.v1.PrivilegedAccessManager.";
const PAM_METHODS: Record<string, string> = {
    [`${PAM_PREFIX}CreateGrant`]: "a grant was requested",
    [`${PAM_PREFIX}ApproveGrant`]: "a grant was approved",
    [`${PAM_PREFIX}RevokeGrant`]: "a grant was revoked",
    PAMActivateGrant: "a grant became active",
};

export interface Finding {
    readonly kind: string;
    readonly when: Date;
    readonly what: string;
}

/** What was fetched: the rule suites of each repository, the audit entries of each action, the entries of the access manager. */
export interface Fetched {
    readonly suites: Readonly<Record<string, unknown>>;
    readonly audit: Readonly<Record<string, unknown>>;
    readonly pam: unknown;
}

type Row = Record<string, unknown>;

function rows(source: string, value: unknown): Row[] {
    if (!Array.isArray(value)) throw new TypeError(`${source}: not a list`);
    return value as Row[];
}

function instant(source: string, value: unknown): Date {
    const when = new Date(String(value));
    if (typeof value !== "string" || Number.isNaN(when.getTime()))
        throw new TypeError(`${source}: an entry without a date`);
    return when;
}

export function collect(fetched: Fetched, now: Date, hours: number): Finding[] {
    const since = new Date(now.getTime() - hours * 3_600_000);
    const found: Finding[] = [];
    for (const repository of REPOSITORIES) {
        const source = `suites-${repository}`;
        for (const suite of rows(source, fetched.suites[repository])) {
            if (
                suite["result"] !== "bypass" &&
                suite["evaluation_result"] !== "bypass"
            )
                continue;
            const when = instant(source, suite["pushed_at"]);
            if (when >= since)
                found.push({
                    kind: "a rule was bypassed",
                    when,
                    what: `${repository}, ${String(suite["ref"] ?? "a ref")}, suite ${String(suite["id"])}`,
                });
        }
    }
    for (const action of AUDIT_ACTIONS) {
        const source = `audit-${action}`;
        for (const entry of rows(source, fetched.audit[action])) {
            const stamp = entry["@timestamp"];
            if (typeof stamp !== "number")
                throw new TypeError(`${source}: an entry without a date`);
            const when = new Date(stamp);
            if (when < since) continue;
            if (
                action !== "protected_branch.policy_override" &&
                entry["actor"] === PIPELINE_ACTOR
            )
                continue;
            found.push({
                kind:
                    action === "protected_branch.policy_override"
                        ? "a branch rule was overridden"
                        : `a ruleset was changed outside the pipeline (${action})`,
                when,
                what: `${String(entry["repo"] ?? "the organization")}, entry ${String(entry["_document_id"] ?? "unnumbered")}`,
            });
        }
    }
    for (const entry of rows("pam", fetched.pam)) {
        const payload = (entry["protoPayload"] ?? {}) as Row;
        const method = String(payload["methodName"]);
        const kind = PAM_METHODS[method];
        if (kind === undefined) continue;
        const when = instant("pam", entry["timestamp"]);
        if (when < since) continue;
        const name = /\/entitlements\/([a-z][a-z0-9-]{3,62})/.exec(
            String(payload["resourceName"] ?? ""),
        );
        found.push({
            kind,
            when,
            what: `entitlement ${name?.[1] ?? "unnamed"}, entry ${String(entry["insertId"] ?? "unnumbered")}`,
        });
    }
    return found.toSorted(
        (a, b) =>
            a.when.getTime() - b.when.getTime() || a.what.localeCompare(b.what),
    );
}

/** The work record, or null when there is nothing to record. */
export function record(
    found: readonly Finding[],
    day: string,
    run: string,
): { stem: string; text: string } | null {
    if (found.length === 0) return null;
    const lines = found
        .map(
            (f, n) =>
                `${String(n + 1)}. ${f.when.toISOString().slice(0, 16)}Z: ${f.kind}: ${f.what}.`,
        )
        .join("\n");
    return {
        stem: `${day}-the-break-glass-of-the-owners-was-used`,
        text: recordText({
            kind: "work-item",
            owner: "platform",
            author: "platform / break-glass-audit (script)",
            created: day,
            title: `The break-glass of the owners was used on ${day}`,
            priority: "high",
            reason: "an alert of the daily check of the break-glass; it satisfies no requirement",
            description: `The daily check of the break-glass found these uses in the last day (${run}). Each is a way out of a block that an owner took; none is wrong in itself. The record names what happened and when, never who or why.\n\n${lines}\n\nWhere each is read in full: a bypass of a rule in the rule insights of the repository (Settings, Rules, Insights); a change of a ruleset in the audit log of the organization; a grant in the Logs Explorer of the cloud organization with the filter \`protoPayload.serviceName="privilegedaccessmanager.googleapis.com"\`, where the owner's justification is.\n\nDone when an owner has written in the Log, for each use, one of: a drill (architecture/runbooks/break-glass.md), a real emergency with what was repaired, or a misuse with what was done about it; and the block or the code that the use changed is back as the code declares it.`,
            note: `platform / break-glass-audit (script): opened by the daily check, ${run}.`,
        }),
    };
}

/** Reads the sources with the sign-in of the daily read and writes the record into `records`, when there is a use. */
export function checkBreakGlass(
    context: Context,
    records: string,
    run: string,
    write: (path: string, text: string) => void,
): Promise<number> {
    return finish(context, async () => {
        signIn(context);
        credentials(context, "plan");
        await githubToken(context);
        const read = (program: string, args: string[]): unknown => {
            const answer = context.exec(program, args);
            if (answer.status !== 0)
                refuse(
                    1,
                    `${program} ${args[0] ?? ""} could not read: a use that could not be looked for is never read as no use`,
                );
            try {
                return JSON.parse(answer.stdout) as unknown;
            } catch {
                throw new Error(
                    `${program} ${args[0] ?? ""} answered with no JSON`,
                );
            }
        };
        const suites: Record<string, unknown> = {};
        for (const repository of REPOSITORIES)
            suites[repository] = read("gh", [
                "api",
                `repos/cocreiamo/${repository}/rulesets/rule-suites?rule_suite_result=bypass&time_period=day&per_page=100`,
            ]);
        const audit: Record<string, unknown> = {};
        for (const action of AUDIT_ACTIONS)
            audit[action] = read("gh", [
                "api",
                `orgs/cocreiamo/audit-log?phrase=action:${action}&include=web&per_page=100`,
            ]);
        const pam = read("gcloud", [
            "logging",
            "read",
            'protoPayload.serviceName="privilegedaccessmanager.googleapis.com"',
            "--project=cocreiamo-infrastructure",
            "--location=eu",
            "--bucket=audit-log",
            "--view=_AllLogs",
            "--freshness=2d",
            "--format=json",
        ]);
        const now = context.now();
        const found = collect({ suites, audit, pam }, now, 24);
        const day = now.toISOString().slice(0, 10);
        const made = record(found, day, run);
        context.out(
            `the last 24 hours hold ${String(found.length)} uses of the break-glass`,
        );
        writeOutput(context, `found=${String(made !== null)}`);
        if (made !== null) {
            write(`${records}/${made.stem}.md`, made.text);
            context.out(`wrote ${made.stem}.md`);
        }
    });
}

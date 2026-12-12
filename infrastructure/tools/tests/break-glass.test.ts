// The daily check of the break-glass of the owners: every use of the last day becomes one record that names
// what and when, never who or why, and a source that cannot be read fails the run.
import { existsSync, readdirSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";

import { verifies } from "../../../shared/core/src/testing.ts";
import { checkBreakGlass } from "../src/audit/break-glass.ts";
import { fake } from "./pipeline/support.ts";

const NOW = new Date("2026-12-11T06:00:00Z");
const HOUR_AGO = "2026-12-11T05:00:00Z";
const LAST_WEEK = "2026-12-04T05:00:00Z";

/** The answers of the platforms on a day the owners used every way out once, by someone named in the entry. */
function answers(url: string): { status?: number; body: unknown } {
    if (url.includes("/repos/cocreiamo/cocreiamo/rulesets/rule-suites"))
        return {
            body: [
                {
                    id: 7,
                    result: "bypass",
                    ref: "refs/heads/main",
                    pushed_at: HOUR_AGO,
                    actor_name: "someone-named",
                },
                {
                    id: 6,
                    result: "bypass",
                    ref: "refs/heads/main",
                    pushed_at: LAST_WEEK,
                },
            ],
        };
    if (url.includes("/rulesets/rule-suites")) return { body: [] };
    if (url.includes("protected_branch.policy_override"))
        return {
            body: [
                {
                    "@timestamp": Date.parse(HOUR_AGO),
                    repo: "cocreiamo/cocreiamo",
                    _document_id: "d1",
                    actor: "someone-named",
                },
            ],
        };
    if (url.includes("repository_ruleset.update"))
        return {
            body: [
                {
                    "@timestamp": Date.parse(HOUR_AGO),
                    repo: "cocreiamo/cocreiamo",
                    _document_id: "d2",
                    actor: "cocreiamo-infrastructure[bot]",
                },
                {
                    "@timestamp": Date.parse(HOUR_AGO),
                    repo: "cocreiamo/cocreiamo-private",
                    _document_id: "d3",
                    actor: "someone-named",
                },
            ],
        };
    if (url.includes("/audit-log")) return { body: [] };
    if (url.startsWith("https://logging.googleapis.com/"))
        return {
            body: {
                entries: [
                    {
                        timestamp: HOUR_AGO,
                        insertId: "i1",
                        protoPayload: {
                            methodName:
                                "google.cloud.privilegedaccessmanager.v1.PrivilegedAccessManager.CreateGrant",
                            resourceName:
                                "organizations/0/locations/global/entitlements/repair-the-pipeline/grants/g",
                            authenticationInfo: {
                                principalEmail: "someone@example.org",
                            },
                            request: { justification: "a private reason" },
                        },
                    },
                ],
            },
        };
    return { status: 404, body: {} };
}

verifies(
    "everyUseOfTheBreakGlassOpensAWorkRecord",
    async () => {
        const stand = fake({
            now: NOW,
            answer: answers,
            env: { GH_TOKEN: "t", GOOGLE_ACCESS_TOKEN: "g" },
        });
        const records = join(stand.root, "work");
        expect(
            await checkBreakGlass(stand.context, {
                records,
                run: "https://run/1",
                hours: 24,
            }),
        ).toBe(0);
        const [file, ...others] = readdirSync(records);
        expect(others).toEqual([]);
        expect(file).toBe(
            "2026-12-11-the-break-glass-of-the-owners-was-used.md",
        );
        const text = stand.read(`work/${String(file)}`);
        expect(text).toContain(
            "a rule was bypassed: cocreiamo, refs/heads/main, suite 7",
        );
        expect(text).toContain(
            "a branch rule was overridden: cocreiamo/cocreiamo, entry d1",
        );
        expect(text).toContain(
            "outside the pipeline (repository_ruleset.update): cocreiamo/cocreiamo-private, entry d3",
        );
        expect(text).toContain(
            "a grant was requested: entitlement repair-the-pipeline, entry i1",
        );
        expect(text, "a change by the pipeline is the apply").not.toContain(
            "entry d2",
        );
        expect(text, "older than a day").not.toContain("suite 6");
        for (const secret of [
            "someone-named",
            "someone@example.org",
            "a private reason",
        ])
            expect(text, "never who or why").not.toContain(secret);
    },
    async () => {
        // A source that refuses fails the run and writes nothing; a day with no use writes nothing.
        const refused = fake({
            now: NOW,
            answer: (url) =>
                url.startsWith("https://logging.")
                    ? { status: 403, body: {} }
                    : answers(url),
        });
        const records = join(refused.root, "work");
        expect(
            await checkBreakGlass(refused.context, {
                records,
                run: "r",
                hours: 24,
            }),
        ).toBe(1);
        expect(refused.errors.join("\n")).toContain(
            "access manager log: status 403",
        );
        expect(existsSync(records)).toBe(false);
        const noList = fake({
            now: NOW,
            answer: (url) =>
                url.includes("policy_override")
                    ? { body: { message: "x" } }
                    : answers(url),
        });
        expect(
            await checkBreakGlass(noList.context, {
                records,
                run: "r",
                hours: 24,
            }),
        ).toBe(1);
        const quiet = fake({
            now: NOW,
            answer: (url) =>
                url.startsWith("https://logging.")
                    ? { body: {} }
                    : { body: [] },
        });
        expect(
            await checkBreakGlass(quiet.context, {
                records,
                run: "r",
                hours: 24,
            }),
        ).toBe(0);
        expect(existsSync(records)).toBe(false);
    },
);

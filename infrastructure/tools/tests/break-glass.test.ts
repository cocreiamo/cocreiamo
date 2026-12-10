import { expect, test } from "vitest";

import {
    checkBreakGlass,
    collect,
    PIPELINE_ACTOR,
    record,
    type Fetched,
} from "../src/audit/break-glass.ts";
import { recordFaults } from "../../../shared/core/src/work.ts";
import { fake } from "./pipeline/support.ts";

const NOW = new Date("2026-12-10T05:00:00Z");
const PERSON = "someone-who-must-stay-out-of-the-record";
const WHY = "a-reason-that-must-stay-out-of-the-record";
const ago = (hours: number): Date =>
    new Date(NOW.getTime() - hours * 3_600_000);

const fetched = (over: Partial<Fetched> = {}): Fetched => ({
    suites: {
        cocreiamo: [
            {
                id: 11,
                ref: "refs/heads/main",
                result: "bypass",
                pushed_at: ago(3).toISOString(),
                actor_name: PERSON,
            },
            { id: 12, result: "pass", pushed_at: ago(2).toISOString() },
            { id: 13, result: "bypass", pushed_at: ago(60).toISOString() },
        ],
        "cocreiamo-private": [],
    },
    audit: {
        "protected_branch.policy_override": [
            {
                "@timestamp": ago(5).getTime(),
                actor: PERSON,
                repo: "cocreiamo/cocreiamo",
            },
        ],
        "repository_ruleset.create": [],
        "repository_ruleset.update": [
            { "@timestamp": ago(4).getTime(), actor: PIPELINE_ACTOR },
            {
                "@timestamp": ago(6).getTime(),
                actor: PERSON,
                repo: "cocreiamo/cocreiamo",
            },
        ],
        "repository_ruleset.destroy": [],
    },
    pam: [
        {
            timestamp: ago(1).toISOString(),
            insertId: "abc",
            protoPayload: {
                methodName:
                    "google.cloud.privilegedaccessmanager.v1.PrivilegedAccessManager.CreateGrant",
                resourceName:
                    "organizations/1/locations/global/entitlements/repair-the-pipeline/grants/x",
                request: { justification: { unstructuredJustification: WHY } },
                authenticationInfo: { principalEmail: PERSON },
            },
        },
        {
            timestamp: ago(1).toISOString(),
            protoPayload: { methodName: "ListGrants" },
        },
    ],
    ...over,
});

test("test_every_use_of_the_break_glass_opens_a_work_record", () => {
    const found = collect(fetched(), NOW, 24);
    const kinds = found.map((f) => f.kind);
    expect(kinds.filter((k) => k === "a rule was bypassed")).toHaveLength(1);
    expect(kinds).toContain("a branch rule was overridden");
    expect(
        kinds.filter((k) =>
            k.startsWith("a ruleset was changed outside the pipeline"),
        ),
    ).toHaveLength(1);
    expect(kinds).toContain("a grant was requested");
    expect(found).toHaveLength(4);
    const made = record(found, "2026-12-10", "the run");
    expect(made).not.toBeNull();
    expect(recordFaults(made?.stem ?? "", made?.text ?? "")).toEqual([]);
    expect(made?.text).not.toContain(PERSON);
    expect(made?.text).not.toContain(WHY);
    expect(made?.text).toContain("entitlement repair-the-pipeline");
    expect(record([], "2026-12-10", "the run")).toBeNull();
});

test("test_every_use_of_the_break_glass_opens_a_work_record_detects_violation", () => {
    expect(collect(fetched(), NOW, 1)).not.toEqual(collect(fetched(), NOW, 24));
    expect(() => collect(fetched({ pam: {} }), NOW, 24)).toThrow("not a list");
    expect(() =>
        collect(
            fetched({
                pam: [{ protoPayload: { methodName: "PAMActivateGrant" } }],
            }),
            NOW,
            24,
        ),
    ).toThrow("without a date");
    expect(() =>
        collect(fetched({ suites: { cocreiamo: [] } }), NOW, 24),
    ).toThrow("not a list");
});

test("a source that cannot be read fails the command and writes nothing (the companion)", async () => {
    const f = fake({
        env: { GITHUB_APP_ID: "", GITHUB_APP_PEM_FILE: "" },
        respond: (call) =>
            call.program === "gcloud" && call.args[0] === "logging"
                ? { status: 1 }
                : { stdout: "[]" },
    });
    const written: string[] = [];
    const code = await checkBreakGlass(f.context, "work", "the run", (p) =>
        written.push(p),
    );
    expect(code).toBe(1);
    expect(written).toEqual([]);
});

// The metering ledger: the schema holds no free text, a record is written once, the monthly report
// reads the ledger alone; and the mapping of each producer's source to records.
import { describe, expect, test } from "vitest";

import { facts } from "../../core/src/index.ts";
import { fitness, verifies } from "../../core/src/testing.ts";
import {
    alreadyWritten,
    contentFaults,
    linesOf,
    missingObjects,
    parseRecord,
    putOnceArgs,
    recordKey,
    recordOf,
    reportOf,
    writeOnceFaults,
    type Usage,
} from "../src/lib/ledger.ts";
import {
    claudeRecords,
    cloudflareRecords,
    githubUsageRecords,
    googleRecords,
    identifierOf,
    workflowRecords,
} from "../src/lib/ledger-producers.ts";

const usage = (over: Partial<Usage> = {}): Usage => ({
    timestamp: "2026-12-11T00:00:00Z",
    actor_id: "github-actions",
    tenant_id: "cocreiamo",
    billing_tenant: "cocreiamo",
    node: "github-actions/cocreiamo/ci",
    model: null,
    tokens_in: null,
    tokens_out: null,
    quantity: "12.5",
    unit: "minutes",
    cost: null,
    currency: null,
    outcome: "ok",
    ...over,
});

fitness("aLedgerRecordHoldsNoFreeText", {
    check: contentFaults,
    conforming: facts.ledger.fields,
    violating: {
        input: {
            ...facts.ledger.fields,
            prompt: { kind: "text" },
            response_summary: { kind: "identifier" },
        },
        violations: [
            "prompt: kind text is not structured",
            "prompt: the name says content (prompt)",
            "response_summary: the name says content (response)",
        ],
    },
});

describe("a record is checked against the schema of its version", () => {
    test("a record of the schema is read back as it was written", () => {
        const record = recordOf(usage(), "github-actions");
        expect(parseRecord(linesOf([record]).trim(), "line")).toEqual(record);
    });
    test("a sentence in an identifier, an unknown field or an unknown version is refused", () => {
        expect(() =>
            recordOf(usage({ node: "the user asked about a contract" }), "p"),
        ).toThrow(/node/);
        const record = recordOf(usage(), "p");
        expect(() =>
            parseRecord(JSON.stringify({ ...record, prompt: "hi" }), "line"),
        ).toThrow(/additional/);
        expect(() =>
            parseRecord(
                JSON.stringify({ ...record, schema_version: 2 }),
                "line",
            ),
        ).toThrow(/schema_version/);
    });
    test("the same usage always gets the same trace", () => {
        expect(recordOf(usage(), "p").trace_id).toBe(
            recordOf(usage(), "p").trace_id,
        );
        expect(recordOf(usage(), "p").trace_id).toMatch(/^[0-9a-f]{32}$/);
    });
});

verifies(
    "aLedgerRecordIsWrittenOnceAndNeverReplaced",
    () => {
        const key = recordKey("2026-12-11", "cloudflare");
        expect(key).toBe("records/v1/2026/12/11/cloudflare.jsonl");
        expect(writeOnceFaults(putOnceArgs("ledger", key, "/tmp/f"))).toEqual(
            [],
        );
        expect(
            alreadyWritten(
                "An error occurred (PreconditionFailed) when calling the PutObject operation",
            ),
        ).toBe(true);
    },
    () => {
        expect(
            writeOnceFaults([
                "s3",
                "cp",
                "/tmp/f",
                "s3://ledger/records/v1/2026/12/11/cloudflare.jsonl",
            ]),
        ).toEqual([
            "the write is s3 cp, not s3api put-object",
            "the write does not carry --if-none-match *",
            "the key  is not a record of a producer for a day or a report of a month",
        ]);
        expect(
            writeOnceFaults([
                "s3api",
                "put-object",
                "--bucket",
                "ledger",
                "--key",
                "records/v1/2026/12/11/cloudflare.jsonl",
                "--body",
                "/tmp/f",
            ]),
        ).toEqual(["the write does not carry --if-none-match *"]);
        expect(alreadyWritten("AccessDenied")).toBe(false);
    },
);

verifies(
    "theMonthlyCostReportIsComputedFromTheLedgerAlone",
    () => {
        const records = [
            recordOf(
                usage({ cost: "1.5", currency: "USD", unit: "minutes" }),
                "a",
            ),
            recordOf(
                usage({
                    node: "github-actions/cocreiamo/x",
                    cost: "0.25",
                    currency: "USD",
                }),
                "a",
            ),
            recordOf(
                usage({
                    node: "workers/sites/requests",
                    unit: "requests",
                    quantity: "10",
                }),
                "b",
            ),
            recordOf(
                usage({
                    timestamp: "2027-01-01T00:00:00Z",
                    cost: "9",
                    currency: "USD",
                }),
                "a",
            ),
        ];
        const report = reportOf("2026-12", records);
        expect(report).toContain(
            "| cocreiamo | github-actions | USD | 1.750000 |",
        );
        expect(report).toContain(
            "| cocreiamo | workers | requests | 10.000000 |",
        );
        expect(report).not.toContain("9.000000");
    },
    () => {
        const lines = linesOf([recordOf(usage(), "a")]).trim();
        const altered = lines.replace(
            '"schema_version":1',
            '"schema_version":7',
        );
        expect(() =>
            parseRecord(altered, "records/v1/2026/12/11/a.jsonl:1"),
        ).toThrow(/records\/v1\/2026\/12\/11\/a.jsonl:1/);
        const held = new Set([recordKey("2026-12-10", "github-actions")]);
        expect(missingObjects("2026-12", held, ["github-actions"])).toContain(
            "records/v1/2026/12/11/github-actions.jsonl",
        );
        expect(
            missingObjects("2026-12", held, ["github-actions"]),
        ).not.toContain("records/v1/2026/12/09/github-actions.jsonl");
    },
);

describe("each producer maps its source to records of the schema", () => {
    const day = "2026-12-11";
    test("GitHub: the cost of Actions per repository, the minutes per workflow and outcome", () => {
        const cost = githubUsageRecords(day, [
            {
                date: `${day}T00:00:00Z`,
                product: "Actions",
                sku: "Actions Linux",
                quantity: 30,
                unitType: "Minutes",
                netAmount: 0,
                repositoryName: "cocreiamo/cocreiamo",
            },
            {
                date: `${day}T00:00:00Z`,
                product: "Packages",
                sku: "storage",
                quantity: 1,
                unitType: "GigabyteHours",
                netAmount: 0.1,
            },
        ]);
        expect(cost).toHaveLength(1);
        expect(cost[0]?.node).toBe("github-actions/cocreiamo/actions-linux");
        const minutes = workflowRecords(day, [
            {
                repository: "cocreiamo",
                path: ".github/workflows/ci.yml",
                conclusion: "success",
                durationMs: 60_000,
            },
            {
                repository: "cocreiamo",
                path: ".github/workflows/ci.yml",
                conclusion: "success",
                durationMs: 30_000,
            },
            {
                repository: "cocreiamo",
                path: ".github/workflows/ci.yml",
                conclusion: "timed_out",
                durationMs: 60_000,
            },
        ]);
        expect(minutes.map((r) => [r.outcome, r.quantity])).toEqual([
            ["ok", "1.5"],
            ["timeout", "1"],
        ]);
        for (const u of [...cost, ...minutes]) recordOf(u, "github-actions");
    });
    test("Cloudflare: Workers and buckets, priced at list price", () => {
        const records = cloudflareRecords(day, {
            workers: [
                {
                    scriptName: "sites",
                    requests: 1_000_000,
                    cpuTimeUs: 2_000_000,
                },
            ],
            r2Operations: [
                {
                    bucketName: "b",
                    actionType: "PutObject",
                    requests: 1_000_000,
                },
                { bucketName: "b", actionType: "GetObject", requests: 10 },
                { bucketName: "b", actionType: "DeleteObject", requests: 5 },
            ],
            r2Storage: [
                { bucketName: "b", payloadSize: 31e9, metadataSize: 0 },
            ],
        });
        const byNode = Object.fromEntries(records.map((r) => [r.node, r]));
        expect(byNode["workers/sites/requests"]?.cost).toBe("0.3");
        expect(byNode["r2/b/class-a-operations"]?.cost).toBe("4.5");
        expect(byNode["r2/b/free-operations"]?.cost).toBe("0");
        expect(byNode["r2/b/storage"]?.quantity).toBe("1");
        for (const u of records) recordOf(u, "cloudflare");
    });
    test("Google Cloud and Claude, while off, already map to the schema", () => {
        const google = googleRecords(day, [
            {
                projectId: "p-1",
                service: "Cloud Storage",
                cost: 0.01,
                currency: "EUR",
                billingTenant: "mellow-river",
            },
            {
                projectId: "p-2",
                service: "BigQuery",
                cost: 0,
                currency: "EUR",
                billingTenant: null,
            },
        ]);
        expect(google.map((r) => r.billing_tenant)).toEqual([
            "mellow-river",
            "cocreiamo",
        ]);
        expect(() =>
            googleRecords(day, [
                {
                    projectId: "p",
                    service: "s",
                    cost: 1,
                    currency: "JPY",
                    billingTenant: null,
                },
            ]),
        ).toThrow(/JPY/);
        const claude = claudeRecords(day, [
            { model: "claude-sonnet-5-5", inputTokens: 10, outputTokens: 5 },
        ]);
        for (const u of [...google, ...claude]) recordOf(u, "p");
    });
    test("an identifier never holds a space or an upper-case letter", () => {
        expect(identifierOf("GitHub Actions", "Linux 4-core")).toBe(
            "github-actions/linux-4-core",
        );
    });
});

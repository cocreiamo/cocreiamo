// The audit log of the edge platform account, read through its API (edgeAuditLogIsReadDailyThroughTheApi).
import { existsSync, mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { expect, test } from "vitest";

import {
    entriesOf,
    readEntries,
    runEdgeLog,
    summary,
    PER_PAGE,
    type Call,
} from "../src/audit/edge-log.ts";
import { fake } from "./pipeline/support.ts";

const entries = [
    { action: { type: "create" }, actor: { email: "x" } },
    { action: { type: "create" }, actor: { email: "x" } },
    { action: { type: "delete" } },
];

test("the entries of an answer are a list, and the summary holds no name and no address", () => {
    expect(entriesOf({ success: true, result: entries })).toEqual(entries);
    expect(summary(entries)).toEqual({ create: 2, delete: 1 });
    expect(Object.keys(summary(entries)).join("")).not.toContain("x");
});

test("a refused answer, or one that is no list, is a refusal that names no value", () => {
    expect(() => entriesOf({ success: false, result: [] })).toThrow(
        "the platform refused the call",
    );
    expect(() => entriesOf({ success: true, result: "not a list" })).toThrow(
        "the audit log is not a list",
    );
    expect(summary([null, { action: null }])).toEqual({ unknown: 2 });
});

const full = Array.from({ length: PER_PAGE }, () => ({
    action: { type: "create" },
}));

test("the audit log is read page after page until a page is not full", async () => {
    const asked: string[] = [];
    const call: Call = (path) => {
        asked.push(path);
        if (path === "/accounts")
            return Promise.resolve({ success: true, result: [{ id: "a" }] });
        const page = Number(path.split("page=").at(-1));
        return Promise.resolve({
            success: true,
            result: page === 1 ? full : [{ action: { type: "delete" } }],
        });
    };
    const target = join(mkdtempSync(join(tmpdir(), "edge-")), "log");
    const stand = fake({ env: { CLOUDFLARE_API_TOKEN: "t" } });
    expect(
        await runEdgeLog(stand.context, { output: target, hours: 26 }, call),
    ).toBe(0);
    expect(readFileSync(target, "utf8").trim().split("\n")).toHaveLength(
        PER_PAGE + 1,
    );
    expect(stand.printed.join("\n")).toContain("delete: 1");
    expect(asked).toHaveLength(3);
    expect(asked[1]).toContain("since=2026-12-08T08:20:30Z");
});

/** An answer that always holds one entry, so a page of one is always full. */
const always: Call = () =>
    Promise.resolve({ success: true, result: [{ id: "a" }] });

test("the audit log is read page after page until a page is not full: what refuses and what stops", async () => {
    const target = join(mkdtempSync(join(tmpdir(), "edge-")), "log");
    const missing = fake({ env: { CLOUDFLARE_API_TOKEN: undefined } });
    expect(
        await runEdgeLog(missing.context, { output: target, hours: 26 }),
    ).toBe(1);
    expect(missing.errors).toEqual([
        "edge_log: no token among the credentials",
    ]);
    const refused = fake({ env: { CLOUDFLARE_API_TOKEN: "t" } });
    expect(
        await runEdgeLog(refused.context, { output: target, hours: 26 }, () =>
            Promise.resolve({ success: false }),
        ),
    ).toBe(1);
    expect(existsSync(target)).toBe(false);
    const endless = fake({ env: { CLOUDFLARE_API_TOKEN: "t" } });
    expect(
        await runEdgeLog(
            endless.context,
            { output: target, hours: 26 },
            always,
            { perPage: 1, maxPages: 1 },
        ),
    ).toBe(1);
    await expect(
        readEntries(always, 1, new Date(), { perPage: 1, maxPages: 1 }),
    ).rejects.toThrow("more pages than the limit");
});

test("a call that does not answer names the path and never the token", async () => {
    const stand = fake({ env: { CLOUDFLARE_API_TOKEN: "secret-token-value" } });
    const failing = {
        ...stand.context,
        fetch: () => Promise.reject(new Error("offline")),
    };
    const target = join(mkdtempSync(join(tmpdir(), "edge-")), "log");
    expect(await runEdgeLog(failing, { output: target, hours: 26 })).toBe(1);
    expect(stand.errors).toEqual(["edge_log: GET /accounts: no answer"]);
    expect(stand.errors.join("")).not.toContain("secret-token-value");
});

// `mise run //shared:ledger:report [-- --month YYYY-MM]`
// Computes from the metering ledger alone the report of the cost per tenant and per service of a month
// (the month before, in UTC, by default) and adds it to the ledger once. A month with a day missing from
// a producer that is on is not reported: the command names the missing objects and fails.
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { parseArgs } from "node:util";

import { FileError, main, requireEnv } from "../../../core/src/index.ts";
import {
    daysOf,
    missingObjects,
    parseRecord,
    recordKey,
    reportKey,
    reportOf,
} from "../lib/ledger.ts";
import { keysUnder, putOnce, read } from "../lib/ledger-store.ts";
import { r2Of } from "../lib/r2.ts";

function lastMonth(): string {
    const d = new Date();
    d.setUTCDate(1);
    d.setUTCMonth(d.getUTCMonth() - 1);
    return d.toISOString().slice(0, 7);
}

await main(() => {
    const { values } = parseArgs({ options: { month: { type: "string" } } });
    const month = values.month ?? lastMonth();
    const r2 = r2Of(
        requireEnv([
            "R2_ACCOUNT_ID",
            "R2_ACCESS_KEY_ID",
            "R2_SECRET_ACCESS_KEY",
            "R2_BUCKET",
        ]),
    );
    const target = reportKey(month);
    if (keysUnder(r2, target).includes(target)) {
        console.log(
            `the report of ${month} is already in the ledger at ${target}`,
        );
        return;
    }
    if (daysOf(month).length === 0) {
        console.log(`${month} is before the ledger starts: nothing to report`);
        return;
    }
    const prefix = recordKey(`${month}-01`, "x").replace(
        /\/01\/x\.jsonl$/,
        "/",
    );
    const held = new Set(keysUnder(r2, prefix));
    const missing = missingObjects(month, held);
    if (missing.length > 0)
        throw new FileError(
            "ledger",
            month,
            `is not complete; missing: ${missing.join(", ")}`,
        );
    const records = [...held].toSorted().flatMap((key) =>
        read(r2, key)
            .split("\n")
            .filter((line) => line !== "")
            .map((line, i) => parseRecord(line, `${key}:${String(i + 1)}`)),
    );
    const result = putOnce(
        r2,
        target,
        reportOf(month, records),
        mkdtempSync(join(tmpdir(), "ledger-")),
    );
    console.log(`the report of ${month}: ${result} at ${target}`);
});

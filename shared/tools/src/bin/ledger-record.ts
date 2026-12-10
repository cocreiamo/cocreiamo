// `mise run //shared:ledger:export-usage [-- --day YYYY-MM-DD]`
// Appends to the metering ledger the records of a day (the day before, in UTC, by default): one object
// per producer that is on, written once; a day already written is kept as it is. No value is printed.
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { parseArgs } from "node:util";

import { facts, main, requireEnv, secretsOf } from "../../../core/src/index.ts";
import { linesOf, recordKey, recordOf, type Usage } from "../lib/ledger.ts";
import {
    cloudflareRecords,
    githubUsageRecords,
    readCloudflare,
    readGithub,
    workflowRecords,
} from "../lib/ledger-producers.ts";
import { putOnce } from "../lib/ledger-store.ts";
import { r2Of } from "../lib/r2.ts";

type Producer = keyof typeof facts.ledger.producers;

function yesterday(): string {
    const d = new Date();
    d.setUTCDate(d.getUTCDate() - 1);
    return d.toISOString().slice(0, 10);
}

await main(async () => {
    const { values } = parseArgs({ options: { day: { type: "string" } } });
    const day = values.day ?? yesterday();
    const env = requireEnv([
        ...secretsOf("ledgerRecord"),
        "R2_BUCKET",
        "GH_TOKEN",
        "GITHUB_ORGANIZATION",
    ]);
    const r2 = r2Of(env);
    const read: Record<Producer, () => Promise<Usage[]>> = {
        "github-actions": async () => {
            const { items, runs } = await readGithub(
                day,
                env.GITHUB_ORGANIZATION,
                env.GH_TOKEN,
            );
            return [
                ...githubUsageRecords(day, items),
                ...workflowRecords(day, runs),
            ];
        },
        cloudflare: async () =>
            cloudflareRecords(
                day,
                await readCloudflare(
                    day,
                    env.R2_ACCOUNT_ID,
                    env.CLOUDFLARE_ANALYTICS_TOKEN,
                ),
            ),
        "google-cloud": () =>
            Promise.reject(
                new Error(
                    "the producer google-cloud has no reader yet: it is turned on with its reader and its credential",
                ),
            ),
        claude: () =>
            Promise.reject(
                new Error(
                    "the producer claude has no reader yet: it is turned on with its reader and its credential",
                ),
            ),
    };
    const folder = mkdtempSync(join(tmpdir(), "ledger-"));
    for (const [name, producer] of Object.entries(facts.ledger.producers)) {
        if (!producer.enabled) {
            console.log(`${name}: off (${producer.reason})`);
            continue;
        }
        const records = (await read[name as Producer]()).map((u) =>
            recordOf(u, name),
        );
        const key = recordKey(day, name);
        const result = putOnce(r2, key, linesOf(records), folder);
        console.log(
            `${name}: ${String(records.length)} records, ${result} at ${key}`,
        );
    }
});

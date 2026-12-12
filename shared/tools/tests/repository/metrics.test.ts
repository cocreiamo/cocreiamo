// The metrics tool on the real monorepo: its records are measured and its own series only grew.
import { commandRunner } from "../../../core/src/process.ts";
import { KEEP_LINKS, STORE_ENV } from "../helpers/keep-links.ts";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

const BIN = join(import.meta.dirname, "../../src/bin/metrics-report.ts");
const MONOREPO = resolve(import.meta.dirname, "../../../..");

test("metrics_report_runs_on_the_monorepo", { timeout: 300_000 }, () => {
    const result = commandRunner.run(
        process.execPath,
        [...KEEP_LINKS, BIN, "--root", MONOREPO],
        {
            maxBuffer: 64 * 1024 * 1024,
            env: { ...process.env, ...STORE_ENV },
        },
    );
    expect(result.status, result.stderr).toBe(0);
});

test("metrics_series_of_the_monorepo_only_grew", () => {
    const result = commandRunner.run(
        process.execPath,
        [
            ...KEEP_LINKS,
            BIN,
            "--check-series",
            "metrics/series.csv",
            "--root",
            MONOREPO,
        ],
        { env: { ...process.env, ...STORE_ENV } },
    );
    expect(result.status, result.stderr).toBe(0);
});

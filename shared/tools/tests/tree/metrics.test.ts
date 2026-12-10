// The metrics tool on the real monorepo: its records are measured and its own series only grew.
import { spawnSync } from "../../../core/src/process.ts";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

const BIN = join(import.meta.dirname, "../../src/bin/metrics-report.ts");
const MONOREPO = resolve(import.meta.dirname, "../../../..");

test("metrics_report_runs_on_the_monorepo", { timeout: 300_000 }, () => {
    const result = spawnSync(process.execPath, [BIN, "--root", MONOREPO], {
        encoding: "utf8",
        maxBuffer: 64 * 1024 * 1024,
    });
    expect(result.status, result.stderr).toBe(0);
});

test("metrics_series_of_the_monorepo_only_grew", () => {
    const result = spawnSync(
        process.execPath,
        [BIN, "--check-series", "metrics/series.csv", "--root", MONOREPO],
        { encoding: "utf8" },
    );
    expect(result.status, result.stderr).toBe(0);
});

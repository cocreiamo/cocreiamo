import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { cloudflareTest, readD1Migrations } from "@cloudflare/vitest-plugin";
import { defineConfig } from "vitest/config";

import { bindingsOf } from "../bindings-config.ts";

const migrations = await readD1Migrations("./migrations");
// The contract the consumer wrote, as a file of the repository (the Pact verifier runs in tests/contract/).
const staleness = readFileSync(resolve(import.meta.dirname, "model/requirements/the-page-says-when-the-checks-have-stopped.sysml"), "utf8");
const contract = readFileSync(resolve(import.meta.dirname, "../sites/contracts/sites-workflow-status.json"), "utf8");

export default defineConfig({
    plugins: [
        cloudflareTest({
            wrangler: { configPath: "./wrangler.jsonc" },
            // The migrations reach the tests as a binding, applied before each file.
            miniflare: {
                bindings: {
                    TEST_MIGRATIONS: migrations,
                    CONTRACT_SITES_WORKFLOW: contract,
                    MODEL_STALENESS: staleness,
                    HEARTBEAT_URL: "https://hc-ping.com/00000000-0000-0000-0000-000000000000",
                    ...(bindingsOf(import.meta.dirname) as unknown as Record<string, string>),
                },
            },
        }),
    ],
    test: {
        setupFiles: ["./tests/setup.ts"],
        coverage: {
            provider: "istanbul",
            include: ["src/**"],
            reportsDirectory: ".cache/coverage",
            reporter: ["text-summary", "json-summary"],
            thresholds: { statements: 95 },
        },
    },
});

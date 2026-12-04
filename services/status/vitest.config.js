import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { cloudflareTest, readD1Migrations } from "@cloudflare/vitest-plugin";
import { defineConfig } from "vitest/config";

import { bindingsOf } from "../bindings-config.mjs";

const migrations = await readD1Migrations("./migrations");
// The contracts the consumers of this Worker's interfaces wrote, as files of the repository.
const contract = readFileSync(resolve(import.meta.dirname, "../sites/contracts/sites-workflow-status.json"), "utf8");

export default defineConfig({
    plugins: [
        cloudflareTest({
            wrangler: { configPath: "./wrangler.jsonc" },
            // The migrations reach the tests as a binding, applied before each file.
            miniflare: { bindings: { TEST_MIGRATIONS: migrations, CONTRACT_SITES_WORKFLOW: contract, ...bindingsOf(import.meta.dirname) } },
        }),
    ],
    test: { setupFiles: ["./tests/setup.js"] },
});

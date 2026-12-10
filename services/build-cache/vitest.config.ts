import { cloudflareTest } from "@cloudflare/vitest-plugin";
import { defineConfig } from "vitest/config";

import { bindingsOf } from "../bindings-config.ts";

export default defineConfig({
    plugins: [
        cloudflareTest({
            wrangler: { configPath: "./wrangler.jsonc" },
            // Made-up values in place of the secrets: no test reaches the storage.
            miniflare: {
                bindings: {
                    R2_ACCOUNT_ID: "0123456789abcdef0123456789abcdef",
                    R2_PARENT_ACCESS_KEY_ID: "parent-access-key-id-of-the-tests",
                    R2_PARENT_SECRET_ACCESS_KEY: "parent-secret-access-key-of-the-tests",
                    // miniflare takes JSON values; the declaration read from wrangler.jsonc is JSON, typed unknown by the shared helper.
                    ...(bindingsOf(import.meta.dirname) as unknown as Record<string, string>),
                },
            },
        }),
    ],
    test: {
        coverage: {
            provider: "istanbul",
            include: ["src/**"],
            reportsDirectory: ".cache/coverage",
            reporter: ["text-summary", "json-summary"],
            thresholds: { statements: 100 },
        },
    },
});

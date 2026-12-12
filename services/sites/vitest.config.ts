import { cloudflareTest } from "@cloudflare/vitest-plugin";
import { defineConfig } from "vitest/config";

import { bindingsOf } from "../bindings-config.ts";

export default defineConfig({
    plugins: [
        cloudflareTest({
            wrangler: { configPath: "./wrangler.jsonc" },
            // A test moves the pointer and asks again at once.
            // miniflare takes JSON values; the declaration read from wrangler.jsonc is JSON, typed unknown by the shared helper.
            // The previews are read through the binding the list of the sites names: the tests bind a bucket of their own for it.
            miniflare: {
                r2Buckets: ["PREVIEWS_UNDER_TEST"],
                bindings: { POINTER_TTL_MS: 0, ...(bindingsOf(import.meta.dirname) as unknown as Record<string, string>) },
            },
        }),
    ],
    test: {
        coverage: {
            provider: "istanbul",
            include: ["src/**"],
            reportsDirectory: ".cache/coverage",
            reporter: ["text-summary", "json-summary"],
            thresholds: { statements: 99 },
        },
    },
});

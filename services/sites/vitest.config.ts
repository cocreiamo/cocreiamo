import { cloudflareTest } from "@cloudflare/vitest-plugin";
import { defineConfig } from "vitest/config";

import { bindingsOf } from "../bindings-config.ts";

export default defineConfig({
    plugins: [
        cloudflareTest({
            wrangler: { configPath: "./wrangler.jsonc" },
            // A test moves the pointer and asks again at once.
            // miniflare takes JSON values; the declaration read from wrangler.jsonc is JSON, typed unknown by the shared helper.
            // The preview bucket of a site is bound in wrangler.jsonc once infrastructure/ has created it; the tests bind one of their own.
            miniflare: {
                r2Buckets: ["SITE_COCREIAMO_WWW_PREVIEW"],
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
            thresholds: { statements: 98 },
        },
    },
});

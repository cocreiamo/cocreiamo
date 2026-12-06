import { cloudflareTest } from "@cloudflare/vitest-plugin";
import { defineConfig } from "vitest/config";

import { bindingsOf } from "../bindings-config.mjs";

export default defineConfig({
    plugins: [
        cloudflareTest({
            wrangler: { configPath: "./wrangler.jsonc" },
            // A test moves the pointer and asks again at once.
            // The preview bucket of a site is bound in wrangler.jsonc once infrastructure/ has created it; the tests bind one of their own.
            miniflare: { r2Buckets: ["SITE_COCREIAMO_WWW_PREVIEW"], bindings: { POINTER_TTL_MS: 0, ...bindingsOf(import.meta.dirname) } },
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

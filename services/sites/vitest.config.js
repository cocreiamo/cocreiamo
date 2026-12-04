import { cloudflareTest } from "@cloudflare/vitest-plugin";
import { defineConfig } from "vitest/config";

import { bindingsOf } from "../bindings-config.mjs";

export default defineConfig({
    plugins: [
        cloudflareTest({
            wrangler: { configPath: "./wrangler.jsonc" },
            // A test moves the pointer and asks again at once.
            miniflare: { bindings: { POINTER_TTL_MS: 0, ...bindingsOf(import.meta.dirname) } },
        }),
    ],
});

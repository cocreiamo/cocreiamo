import { cloudflareTest, readD1Migrations } from "@cloudflare/vitest-plugin";
import { defineConfig } from "vitest/config";

const migrations = await readD1Migrations("./migrations");

export default defineConfig({
    plugins: [
        cloudflareTest({
            wrangler: { configPath: "./wrangler.jsonc" },
            // The migrations reach the tests as a binding, applied before each file.
            miniflare: { bindings: { TEST_MIGRATIONS: migrations } },
        }),
    ],
    test: {
        setupFiles: ["./tests/setup.js"],
        coverage: {
            provider: "istanbul",
            include: ["src/**"],
            reportsDirectory: ".cache/coverage",
            reporter: ["text-summary", "json-summary"],
            thresholds: { statements: 94 },
        },
    },
});

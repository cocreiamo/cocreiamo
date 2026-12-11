import { join } from "node:path";
import { defineConfig } from "vitest/config";

// In CI, TEST_RESULTS_DIR asks for JUnit results, which Trunk Flaky Tests reads (.github/pipeline/checks.cue).
const results = process.env["TEST_RESULTS_DIR"];

export default defineConfig({
    test: {
        ...(results
            ? {
                  reporters: ["default", "junit"],
                  outputFile: { junit: join(results, "shared-tools.xml") },
              }
            : {}),
        coverage: {
            provider: "istanbul",
            include: ["src/**"],
            reportsDirectory: ".cache/coverage",
            reporter: ["text-summary", "json-summary"],
            thresholds: { statements: 77, autoUpdate: true },
        },
        testTimeout: 120_000,
        include: ["tests/**/*.test.ts"],
        root: import.meta.dirname,
    },
});

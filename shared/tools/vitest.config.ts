import { defineConfig } from "vitest/config";

export default defineConfig({
    test: {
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

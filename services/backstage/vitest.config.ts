import { defineConfig } from "vitest/config";

export default defineConfig({
    test: {
        include: ["tests/**/*.test.ts"],
        coverage: {
            provider: "istanbul",
            include: ["src/access.ts"],
            reportsDirectory: ".cache/coverage",
            reporter: ["text-summary", "json-summary"],
            thresholds: { statements: 100 },
        },
    },
});

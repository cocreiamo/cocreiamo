import { defineConfig } from "vitest/config";

export default defineConfig({
    test: {
        include: ["tests/**/*.test.ts"],
        root: import.meta.dirname,
        testTimeout: 180_000,
    },
});

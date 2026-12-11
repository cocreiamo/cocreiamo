// The tests Stryker runs against each mutant: those of the logic. The tests of tests/tree read the
// repository itself (the model, the generated files, the workflows), so an instrumented source changes
// what they read; they stay in the check task (requirement mutationScoresFollowTheFloor).
import { defineConfig, mergeConfig } from "vitest/config";

import base from "./vitest.config.ts";

export default mergeConfig(
    base,
    defineConfig({
        test: {
            coverage: { enabled: false },
            exclude: ["tests/tree/**", "**/node_modules/**"],
        },
    }),
);

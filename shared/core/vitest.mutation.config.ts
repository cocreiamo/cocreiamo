// The tests Stryker runs against each mutant: those of the logic. The tests of tests/tree read the
// repository itself (generated files, facts, workflows), so an instrumented source changes what they
// read; they stay in the check task (requirement mutationScoresFollowTheFloor).
import { defineConfig, mergeConfig } from "vitest/config";

import base from "./vitest.config.ts";

export default mergeConfig(
    base,
    defineConfig({
        test: { exclude: ["tests/tree/**", "**/node_modules/**"] },
    }),
);

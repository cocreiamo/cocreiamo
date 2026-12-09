import { describe, expect, test } from "vitest";

import { companionName, snake, testName } from "../src/requirements.ts";
import { fitness } from "../src/testing.ts";

describe("the names a requirement gives its tests", () => {
    test("a requirement in camel case becomes the verification of the model", () => {
        expect(
            testName("aBranchLeftWithoutAPullRequestIsAdoptedOrRemoved"),
        ).toBe(
            "test_a_branch_left_without_a_pull_request_is_adopted_or_removed",
        );
    });

    test("the companion carries the suffix of the model", () => {
        expect(companionName("workflowShellHoldsNoExpression")).toBe(
            "test_workflow_shell_holds_no_expression_detects_violation",
        );
    });

    test("digits and runs of capitals do not split a word", () => {
        expect(snake("workflowsUseSHA256Pins")).toBe(
            "workflows_use_sha256_pins",
        );
    });
});

describe("the helper of a check and its companion", () => {
    // Declares the two tests of the requirement; the name is checked by the compiler against the model.
    fitness("workflowShellHoldsNoExpression", {
        check: (names: readonly string[]) =>
            names.filter((name) => name === ""),
        conforming: ["a"],
        violating: { input: ["a", ""], violations: [""] },
    });
});

// The helper of a check and its companion (shared/skills/writing-fitness-functions, rule 6). It is
// the only place that imports the test runner, so the rest of the core runs outside a test.
import { expect, test } from "vitest";

import type { RequirementName } from "./generated/requirements.ts";
import { companionName, testName } from "./requirements.ts";

export interface Fitness<Input, Violation> {
    /** The check: a pure function of its input that returns every violation it finds. */
    readonly check: (input: Input) => readonly Violation[];
    /** An input of the good case: the check reports nothing. */
    readonly conforming: Input;
    /** A deliberately wrong input: the check reports exactly these violations. */
    readonly violating: {
        readonly input: Input;
        readonly violations: readonly Violation[];
    };
}

/**
 * Declares, for one requirement, the test of its check and the companion that feeds it a violation.
 * Both names derive from the requirement, so a check without its companion, or a companion named
 * otherwise than the verification of the model, cannot be written.
 */
export function fitness<Input, Violation>(
    requirement: RequirementName,
    spec: Fitness<Input, Violation>,
): void {
    test(testName(requirement), () => {
        expect(spec.check(spec.conforming)).toEqual([]);
    });
    test(companionName(requirement), () => {
        expect(spec.check(spec.violating.input)).toEqual(
            spec.violating.violations,
        );
    });
}

/**
 * Declares, for one requirement, a test and its companion whose bodies are written out, for a
 * check that does not reduce to one input and its violations (a command that runs in a temporary
 * repository, several wrong inputs fed one after the other). The names are those of `fitness`.
 */
export function verifies(
    requirement: RequirementName,
    holds: () => void | Promise<void>,
    detectsViolation: () => void | Promise<void>,
): void {
    test(testName(requirement), holds);
    test(companionName(requirement), detectsViolation);
}

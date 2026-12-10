// The helpers of the tests of this folder. A check is declared as a `spec` (the check, an input that
// conforms and the wrong inputs with the violations each must report) and two tests with the
// literal titles of the model: `test_x` (`holds`) and `test_x_detects_violation` (`rejects`). A
// verification named after its requirement uses `fitness` of the core instead.
import { expect } from "vitest";

export interface Violating<Input, Violation> {
    readonly input: Input;
    /** The exact violations, or "any" when the companion only shows that the check does not let the input pass. */
    readonly violations: readonly Violation[] | "any";
}

export interface Spec<Input, Violation> {
    readonly check: (input: Input) => readonly Violation[];
    readonly conforming: Input;
    readonly violating: readonly Violating<Input, Violation>[];
}

export const specOf = <Input, Violation>(
    spec: Spec<Input, Violation>,
): Spec<Input, Violation> => spec;

/** The body of the test: the conforming input has no violation. */
export const holds =
    <Input, Violation>(spec: Spec<Input, Violation>) =>
    (): void => {
        expect(spec.check(spec.conforming)).toEqual([]);
    };

/** The body of the companion: each wrong input is reported. */
export const rejects =
    <Input, Violation>(spec: Spec<Input, Violation>) =>
    (): void => {
        expect(spec.violating.length).toBeGreaterThan(0);
        for (const wrong of spec.violating) {
            const found = spec.check(wrong.input);
            if (wrong.violations === "any")
                expect(found.length).toBeGreaterThan(0);
            else expect(found).toEqual(wrong.violations);
        }
    };

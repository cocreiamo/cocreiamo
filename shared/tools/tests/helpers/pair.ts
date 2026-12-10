// A test and its companion for a check that no requirement of a model names: the names are the
// Python-era ones, `<name>` and `<name>_detects_violation`.
import { test } from "vitest";

export function pair(
    name: string,
    holds: () => void | Promise<void>,
    detectsViolation: () => void | Promise<void>,
): void {
    test(name, holds);
    test(`${name}_detects_violation`, detectsViolation);
}

// Traceability between the requirements model and the tests: every requirement is verified, every
// verification is a test of the same name (or listed as pending), every requirement names its
// moment, and every check has been seen failing.
import {
    children,
    identifier,
    isRequirement,
    MOMENTS,
    type Element,
    type Model,
} from "../model.ts";

/** Short names of the requirements that no verification reaches; `verified` holds the identifiers the shared reader gives (`verifications` of shared/core/src/sysml.ts). */
export function unverified(
    model: Model,
    verified: ReadonlySet<string>,
): string[] {
    function isVerified(requirement: Element): boolean {
        if (verified.has(identifier(requirement) ?? "")) return true;
        const nested = children(model, requirement).filter((c) =>
            isRequirement(model, c),
        );
        return nested.length > 0 && nested.every(isVerified);
    }
    return [...model.values()]
        .filter((r) => isRequirement(model, r) && !isVerified(r))
        .map((r) => identifier(r) ?? "")
        .toSorted();
}

/** `names` are the verifications of the model, `tests` the written tests and `pending` the listed ones. */
export function traceFaults(
    names: ReadonlySet<string>,
    tests: ReadonlySet<string>,
    pending: ReadonlySet<string>,
): string[] {
    const faults: string[] = [];
    const without = [...names]
        .filter((n) => !tests.has(n) && !pending.has(n))
        .toSorted();
    if (without.length > 0)
        faults.push(`verifications with no test: ${without.join(", ")}`);
    const orphans = [...tests].filter((t) => !names.has(t)).toSorted();
    if (orphans.length > 0)
        faults.push(`tests that verify nothing: ${orphans.join(", ")}`);
    const both = [...pending].filter((p) => tests.has(p)).toSorted();
    if (both.length > 0)
        faults.push(`written tests listed as pending: ${both.join(", ")}`);
    const gone = [...pending].filter((p) => !names.has(p)).toSorted();
    if (gone.length > 0)
        faults.push(`pending entries not in the model: ${gone.join(", ")}`);
    return faults;
}

export interface Mark {
    readonly kind: string;
    readonly name: string;
    readonly id: string;
    readonly named: ReadonlySet<string>;
}

/**
 * `marks` is what marks each element; `numbered` {id: short name} of the requirements that must
 * name a moment. The validator reports neither a marker on something that is not a requirement
 * nor a moment that does not exist.
 */
export function momentFaults(
    marks: readonly Mark[],
    numbered: Readonly<Record<string, string>>,
): string[] {
    const faults: string[] = [];
    const marked = new Map<string, ReadonlySet<string>>();
    for (const { kind, name, id, named } of marks) {
        if (kind !== "RequirementUsage")
            faults.push(`${name}: marked, and not a requirement`);
        if (
            named.size !== 1 ||
            ![...named].every((m) => (MOMENTS as readonly string[]).includes(m))
        )
            faults.push(
                `${name}: names ${[...named].toSorted().join(", ")}, not one moment`,
            );
        if (marked.has(id)) faults.push(`${name} is marked twice`);
        marked.set(id, named);
    }
    for (const [id, short] of Object.entries(numbered))
        if (!marked.has(id)) faults.push(`${short} names no moment`);
    const covered = new Set(
        [...marked.values()].flatMap((named) => [...named]),
    );
    if (!MOMENTS.every((moment) => covered.has(moment)))
        faults.push("a moment has no requirement");
    return faults;
}

export const SUFFIX = "_detects_violation";

/** A check has been seen failing: each test has a companion, and a companion has its test. */
export function companionFaults(names: Iterable<string>): string[] {
    const all = new Set(names);
    const sorted = [...all].toSorted();
    return [
        ...sorted
            .filter((n) => !n.endsWith(SUFFIX) && !all.has(n + SUFFIX))
            .map((n) => `${n}: no companion shows it failing`),
        ...sorted
            .filter(
                (n) =>
                    n.endsWith(SUFFIX) && !all.has(n.slice(0, -SUFFIX.length)),
            )
            .map((n) => `${n}: the companion of no test`),
    ];
}

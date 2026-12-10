import { expect, test } from "vitest";

import { matrixText, sourceFaults } from "../src/model-sources.ts";
import type { Marker as Fields } from "../../../shared/core/src/trace.ts";

const GOOD: Fields[] = [{ kind: "decision", decision: "2026-01-01-d1" }];

function faults(
    names: string[],
    sources: Record<string, Fields[]>,
    applicabilities: Record<string, Fields> = {},
    verified: string[] | undefined = undefined,
): string[] {
    return sourceFaults(
        new Set(names),
        new Map(Object.entries(sources)),
        new Map(Object.entries(applicabilities)),
        new Set(verified ?? names),
        new Set(["2026-01-01-d1"]),
    );
}

test("test_every_requirement_has_a_source", () => {
    expect(faults(["a"], { a: GOOD })).toEqual([]);
});

test("test_every_requirement_has_a_source_detects_violation", () => {
    expect(faults(["a"], {})).toEqual([
        "a: no source (kind clause, stakeholder or decision)",
    ]);
});

test("test_a_decision_source_names_a_file_detects_violation", () => {
    expect(
        faults(["a"], {
            a: [{ kind: "decision", decision: "2026-01-01-missing" }],
        }),
    ).toEqual(["a: no file decisions/2026-01-01-missing.md"]);
});

test("test_a_stakeholder_source_names_a_requirement_detects_violation", () => {
    const good = { b: GOOD, a: [{ kind: "stakeholder", stakeholder: "b" }] };
    expect(faults(["a", "b"], good)).toEqual([]);
    expect(
        faults(["a"], { a: [{ kind: "stakeholder", stakeholder: "nobody" }] }),
    ).toHaveLength(1);
});

test("test_a_clause_source_has_applicability_and_rationale_detects_violation", () => {
    const clause = { a: [{ kind: "clause", standard: "S", clause: "1" }] };
    const ok = { a: { applicability: "applies", rationale: "it is used" } };
    expect(faults(["a"], clause, ok)).toEqual([]);
    for (const kind of ["applies", "tailored", "notApplicable", "toDecide"])
        expect(
            faults(["a"], clause, {
                a: { applicability: kind, rationale: "it is used" },
            }),
        ).toEqual([]);
    const needs = ["a: a clause source needs an applicability"];
    expect(
        faults(["a"], clause, {
            a: { applicability: "maybe", rationale: "it is used" },
        }),
    ).toEqual(needs);
    expect(faults(["a"], clause)).toEqual(needs);
    expect(
        faults(["a"], clause, {
            a: { applicability: "applies", rationale: " " },
        }),
    ).toEqual(["a: an applicability needs a rationale"]);
    expect(
        faults(["a"], { a: [{ kind: "clause", standard: "S" }] }, ok),
    ).toContain("a: a clause source has no clause");
});

test("test_every_requirement_is_verified_detects_violation", () => {
    expect(faults(["a"], { a: GOOD }, {}, [])).toEqual([
        "a: nothing verifies it",
    ]);
});

const CLAUSES = new Map<string, Fields[]>([
    ["b", [{ kind: "clause", standard: "ISO 27001", clause: "A.5.2" }]],
    ["a", [{ kind: "clause", standard: "ISO 27001", clause: "A.5.1" }]],
    ["c", [{ kind: "clause", standard: "GDPR", clause: "Art. 5" }]],
    ["d", GOOD],
]);
const APPLIES = new Map<string, Fields>(
    ["a", "b", "c"].map((n) => [n, { applicability: "applies" }]),
);

test("test_the_matrix_has_one_table_per_standard_and_one_row_per_clause", () => {
    const text = matrixText(CLAUSES, APPLIES, new Map([["a", {}]]));
    expect(text.split("\n").filter((l) => l.startsWith("## "))).toEqual([
        "## GDPR",
        "## ISO 27001",
    ]);
    expect(text).toContain("| A.5.1 | applies | a | yes |");
    expect(text).toContain("| A.5.2 | applies | b |  |");
    expect(text.indexOf("A.5.1")).toBeLessThan(text.indexOf("A.5.2"));
    expect(text).not.toContain("| d |");
});

test("test_the_matrix_is_the_same_whatever_order_the_model_lists_requirements_in", () => {
    const reordered = new Map([...CLAUSES].toReversed());
    expect(matrixText(CLAUSES, APPLIES, new Map())).toEqual(
        matrixText(reordered, APPLIES, new Map()),
    );
});

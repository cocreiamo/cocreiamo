import { expect, test } from "vitest";

import {
    adrIndex,
    pendingToml,
    testNames,
    traceFaults,
} from "../src/lib/service-generate.ts";

test("the ADR index lists the records by number", () => {
    const text = adrIndex([
        {
            number: 2,
            path: "docs/adr/0002-b.md",
            title: "B",
            status: "Proposed",
        },
        {
            number: 1,
            path: "docs/adr/0001-a.md",
            title: "A",
            status: "Accepted",
        },
    ]);
    expect(text.indexOf("[0001]")).toBeLessThan(text.indexOf("[0002]"));
    expect(text).toContain("- [0002](0002-b.md) B (proposed)");
});

test("the pending list names the verifications whose test is not written", () => {
    const found = new Map([
        ["test_a", new Set(["a"])],
        ["test_b", new Set(["b"])],
    ]);
    expect(pendingToml(found, new Set(["test_a"]))).toContain('  "test_b",');
    expect(pendingToml(found, new Set(["test_a", "test_b"]))).toContain(
        "pending = []",
    );
});

test("the test runner's names lose the groups they are in", () => {
    expect(testNames('[{"name":"group > test_a"},{"name":"test_b"}]')).toEqual(
        new Set(["test_a", "test_b"]),
    );
});

test("a test that verifies nothing is a fault", () => {
    expect(
        traceFaults(
            new Map(),
            new Map([["test_a", new Set(["a"])]]),
            new Set(["test_x"]),
        ),
    ).toEqual(["tests that verify nothing: ['test_x']"]);
});

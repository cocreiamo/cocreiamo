import { describe, expect, test } from "vitest";

import { orderKeys, withPins } from "../src/generate.ts";

const pin = "actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1";

describe("the version of a pinned action", () => {
    test("is written as the comment the update bot reads, beside its uses line", () => {
        expect(
            withPins(`steps:\n  - uses: ${pin}\n    with:\n      ref: x\n`, {
                [pin]: "v7.0.1",
            }),
        ).toBe(`steps:\n  - uses: ${pin} # v7.0.1\n    with:\n      ref: x\n`);
    });

    test("is left out for an action that is not in the registry, so the generator never invents a version", () => {
        expect(withPins(`  - uses: ${pin}\n`, {})).toBe(`  - uses: ${pin}\n`);
    });
});

describe("the order of the keys of a generated workflow", () => {
    test("is the conventional one, and a key it does not know keeps its place after them", () => {
        const ordered = orderKeys({
            run: "x",
            zeta: 1,
            name: "n",
            env: { B: "b" },
            uses: "u",
        });
        expect(Object.keys(ordered as object)).toEqual([
            "name",
            "env",
            "uses",
            "run",
            "zeta",
        ]);
    });
});

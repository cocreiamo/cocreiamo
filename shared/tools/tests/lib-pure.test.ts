// The pure parts of the requirement tools: the similarity of two statements, the language rules of a
// statement, and the Markdown view of the requirements. Each test states one behaviour a reader depends on.
import { mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, test } from "vitest";

import {
    findings,
    languageFaults,
    normalise,
    passives,
    readAllow,
} from "../src/lib/language.ts";
import { ratio } from "../src/lib/similarity.ts";
import { describeSource, render, select } from "../src/lib/view.ts";

describe("similarity", () => {
    test("two equal texts have a ratio of one", () => {
        expect(ratio("the tool shall check", "the tool shall check")).toBe(1);
    });

    test("two empty texts have a ratio of one", () => {
        expect(ratio("", "")).toBe(1);
    });

    test("texts that share no character have a ratio of zero", () => {
        expect(ratio("abc", "xyz")).toBe(0);
        expect(ratio("abc", "")).toBe(0);
    });

    test("a text with one block changed keeps the ratio of the matching blocks", () => {
        // matches "abcd" and "fgh": 2 * 7 / 16
        expect(ratio("abcdXfgh", "abcdYfgh")).toBeCloseTo(14 / 16);
    });

    test("the ratio does not depend on which of two texts is first when their blocks are alike", () => {
        expect(ratio("abcdef", "abcxef")).toBeCloseTo(
            ratio("abcxef", "abcdef"),
        );
    });

    test("a long text of one popular character still matches the equal text", () => {
        const text = `${"a".repeat(300)}b${"a".repeat(300)}`;
        expect(ratio(text, text)).toBe(1);
        expect(ratio(text, "a".repeat(601))).toBeGreaterThan(0.49);
    });
});

describe("language", () => {
    test("a statement is read on one line without the stars of a comment block", () => {
        expect(normalise("The tool shall\n   * do it\n * well. ")).toBe(
            "The tool shall do it well.",
        );
    });

    test("a statement with one shall and no fault has no finding", () => {
        expect(findings("The tool shall write the file.")).toEqual([]);
    });

    test("a statement with no shall is found", () => {
        expect(findings("The tool writes the file.")).toEqual([
            { rule: "no-shall", term: "shall" },
        ]);
    });

    test("a statement with two shall is found once as many", () => {
        expect(
            findings("The tool shall write and shall read.").map((f) => f.rule),
        ).toEqual(["many-shall"]);
    });

    test("a passive with no actor is found and a passive with an actor is not", () => {
        expect(passives("It shall be written to disk.")).toEqual([
            { rule: "passive", term: "be written" },
        ]);
        expect(passives("It shall be written by the tool.")).toEqual([]);
        expect(passives("It shall not be deleted.")).toEqual([
            { rule: "passive", term: "be deleted" },
        ]);
        expect(passives("It shall be fast.")).toEqual([]);
    });

    test("the actor of the next sentence does not lift a passive", () => {
        expect(
            passives("It shall be written. A tool does it by hand.").length,
        ).toBe(1);
    });

    test("a term is found as many times as the statement holds it", () => {
        const found = findings("The tool shall run fast and fast.");
        expect(found).toEqual([
            { rule: "vague", term: "fast" },
            { rule: "vague", term: "fast" },
        ]);
        expect(findings("The tool shall run faster.")).toEqual([
            { rule: "vague", term: "faster" },
        ]);
    });

    test("a fault is reported for each requirement and finding, sorted", () => {
        const docs = new Map([
            ["b", "It writes."],
            ["a", "It writes."],
        ]);
        expect(languageFaults(docs, [])).toEqual([
            "a: no-shall: 'shall'",
            "b: no-shall: 'shall'",
        ]);
    });

    test("an allow entry lifts the finding it names", () => {
        const docs = new Map([["a", "It writes."]]);
        const allow = [
            {
                entry: {
                    requirement: "a",
                    rule: "no-shall",
                    reason: "a reason of four words",
                },
                faults: [],
            },
        ];
        expect(languageFaults(docs, allow)).toEqual([]);
    });

    test("an allow entry that lifts nothing or names no requirement is a fault", () => {
        const docs = new Map([["a", "The tool shall write."]]);
        const entry = (requirement: string) => ({
            entry: { requirement, rule: "no-shall", reason: "x y z w" },
            faults: [],
        });
        expect(languageFaults(docs, [entry("a")])).toEqual([
            "allow: a/no-shall lifts no finding, remove it",
        ]);
        expect(languageFaults(docs, [entry("zz")])).toEqual([
            "allow: zz is not a requirement",
        ]);
    });

    test("the allow file is read with the faults of each entry", () => {
        const dir = mkdtempSync(join(tmpdir(), "language-"));
        const path = join(dir, "allow.toml");
        expect(readAllow(path)).toEqual([]);
        writeFileSync(
            path,
            [
                "[[allow]]",
                'requirement = "a"',
                'rule = "no-shall"',
                'reason = "a reason of four words"',
                "",
                "[[allow]]",
                'rule = "nothing"',
                'reason = "short"',
                "",
            ].join("\n"),
        );
        const [good, bad] = readAllow(path);
        expect(good?.faults).toEqual([]);
        expect(bad?.faults).toHaveLength(3);
        expect(bad?.faults[0]).toBe("an allow entry has no requirement");
    });
});

describe("view", () => {
    test("a source is described by its kind and its value", () => {
        expect(
            describeSource({
                kind: "clause",
                standard: "ISO 1",
                clause: "3.2",
            }),
        ).toBe("ISO 1 clause 3.2");
        expect(describeSource({ kind: "decision", decision: "d1" })).toBe(
            "decision d1",
        );
        expect(describeSource({})).toBe("null null");
    });

    test("the requirements are split between stakeholders and the others", () => {
        const docs = new Map([
            ["a", "x"],
            ["b", "y"],
        ]);
        const stakeholders = new Set(["a"]);
        expect([...select(docs, stakeholders, "strs").keys()]).toEqual(["a"]);
        expect([...select(docs, stakeholders, "syrs").keys()]).toEqual(["b"]);
    });

    test("the view groups by type and lists the rows that have a value", () => {
        const text = render(
            "Title",
            new Map([
                ["beta", "The tool\n * shall b."],
                ["alpha", ""],
                ["gamma", "The tool shall c."],
            ]),
            new Map([["beta", [{ kind: "decision", decision: "d1" }]]]),
            new Map([
                ["beta", [{ type: "quality", rationale: "Why", risk: "low" }]],
                ["alpha", [{ type: "functional", priority: "high" }]],
            ]),
            new Map([["test_beta", new Set(["beta"])]]),
        );
        expect(text.startsWith("# Title\n")).toBe(true);
        expect(text).toContain("Requirements: 3.");
        expect(text.indexOf("## Functional requirements")).toBeLessThan(
            text.indexOf("## Quality requirements"),
        );
        expect(text).toContain("### alpha\n\n(no statement)");
        expect(text).toContain("The tool shall b.");
        expect(text).toContain("- Rationale: Why");
        expect(text).toContain("- Sources: decision d1");
        expect(text).toContain("- Verified by: test_beta");
        expect(text).toContain("- Priority: high");
        expect(text).toContain("## Requirements with no type\n\n### gamma");
        expect(text.endsWith("\n")).toBe(true);
        expect(text.endsWith("\n\n")).toBe(false);
    });
});

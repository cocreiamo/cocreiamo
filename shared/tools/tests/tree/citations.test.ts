import { describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import {
    citationFaults,
    repositoryFiles,
    rulesOf,
    skillRules,
} from "../../src/lib/citations.ts";
import { SHARED } from "../helpers/tree-roots.ts";

// This file holds examples of citations, so it is not scanned.
const THIS_FILE = "tools/tests/tree/citations.test.ts";

const skills = skillRules(SHARED);
const held = repositoryFiles(SHARED, [THIS_FILE]);

const sample = { "a-skill": new Set([1, 2, 3]), other: new Set([1]) };
const faults = (text: string, path = "f.md"): string[] =>
    citationFaults({ [path]: text }, sample);

describe("citations", () => {
    test("the scan reads the model, the typed code and the scripts of mise-tasks", () => {
        expect(skills["running-tests"]?.size).toBeGreaterThan(0);
        expect(Object.keys(held)).toEqual(
            expect.arrayContaining([
                "requirements/shared.sysml",
                "tools/src/lib/citations.ts",
            ]),
        );
        expect(
            Object.keys(held).some((name) => name.startsWith("mise-tasks/")),
        ).toBe(true);
    });

    test("the forms a citation takes, and the numbers that do not exist", () => {
        expect(faults("see `skills/a-skill/SKILL.md`, rule 2.")).toEqual([]);
        expect(faults("rules 1 to 3 of `skills/a-skill/SKILL.md`")).toEqual([]);
        expect(faults("rule 2 of the skill a-skill")).toEqual([]);
        expect(faults("skill: other, rule 1 (written)")).toEqual([]);
        expect(faults("as in (rule 3)", "skills/a-skill/SKILL.md")).toEqual([]);
        expect(faults("skills/a-skill/SKILL.md,\n rule 4")).toHaveLength(1);
        expect(faults("`skills/a-skill/SKILL.md`, rules 2 to 5")).toHaveLength(
            2,
        );
        expect(faults("`skills/a-skill/SKILL.md`, rules 1 and 9")).toHaveLength(
            1,
        );
        expect(faults("rule 12 of `skills/other/SKILL.md`")).toHaveLength(1);
        expect(faults("rule 9 of the skill a-skill")).toHaveLength(1);
        expect(faults("a-skill, rule 7")).toHaveLength(1);
        expect(faults("`skills/gone/SKILL.md`, rule 1")).toHaveLength(1);
        expect(
            faults("as in (rule 7)", "skills/a-skill/SKILL.md"),
        ).toHaveLength(1);
        // unnamed, outside a skill
        expect(faults("a note says rule 7", "mise-tasks/x/y.ts")).toEqual([]);
    });

    test("the rules of a skill are the numbered lines of its Rules section", () => {
        const text =
            "1. **A rule.**\n2. Unverified: **b**\n\n## Questions\n\n9. **Not a rule.**";
        expect(rulesOf(`## Rules\n\n${text}`)).toEqual(new Set([1, 2]));
    });

    test("the limit: a number that exists passes, whether or not it is the rule meant", () => {
        expect(faults("rules 2 to 3 of `skills/a-skill/SKILL.md`")).toEqual([]);
    });
});

fitness("ruleCitationsResolve", {
    check: (files: Readonly<Record<string, string>>) =>
        citationFaults(files, skills),
    conforming: held,
    violating: {
        input: { "f.md": "see skills/running-tests/SKILL.md, rule 9999" },
        violations: [
            `f.md: cites rule 9999 of running-tests, which has rules [${[...(skills["running-tests"] ?? [])].toSorted((a, b) => a - b).join(", ")}]`,
        ],
    },
});

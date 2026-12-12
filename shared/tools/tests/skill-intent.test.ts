// The intent of a skill, on texts built here: a gerund name, a "Use when <task>" description in the
// third person within the limit of the format, and a procedure of numbered rules.
import { describe, expect, test } from "vitest";

import {
    DESCRIPTION_LIMIT,
    intentFaults,
    MINIMUM_RULES,
    skillsIntentFaults,
} from "../src/lib/skill-intent.ts";

const skill = (description: string, rules = "1. One.\n2. Two.\n"): string =>
    `---\nname: x\ndescription: ${description}\n---\n# X\n\n## Rules\n\n${rules}`;

const GOOD = skill("Use when writing a check of the tree");

describe("the intent of a skill", () => {
    test("a gerund name, a task description and two rules have no fault", () => {
        expect(DESCRIPTION_LIMIT).toBe(1024);
        expect(MINIMUM_RULES).toBe(2);
        expect(intentFaults("writing-checks", GOOD)).toEqual([]);
        expect(intentFaults("running", GOOD)).toEqual([]);
    });

    test("a name that does not start with a gerund", () => {
        expect(intentFaults("checks-writing", GOOD)).toEqual([
            "name 'checks-writing' does not start with the activity as a gerund (writing-..., using-..., running-...)",
        ]);
    });

    test("a description that does not start with a task of at least three words", () => {
        const trigger =
            "description does not start with 'Use when' followed by the task the agent is doing";
        expect(
            intentFaults("writing-x", skill("Use when writing checks")),
        ).toEqual([trigger]);
        expect(
            intentFaults("writing-x", skill("Load it when writing a check")),
        ).toEqual([trigger]);
        expect(
            intentFaults("writing-x", skill("Use when writing a check")),
        ).toEqual([]);
        expect(intentFaults("writing-x", "no front matter")).toContain(trigger);
    });

    test("a description over the limit of the format, and one exactly at it", () => {
        const at = `Use when writing a check ${"a".repeat(DESCRIPTION_LIMIT - 25)}`;
        expect(at.length).toBe(DESCRIPTION_LIMIT);
        expect(intentFaults("writing-x", skill(at))).toEqual([]);
        expect(intentFaults("writing-x", skill(`${at}a`))).toEqual([
            `description is ${DESCRIPTION_LIMIT + 1} characters, over ${DESCRIPTION_LIMIT}`,
        ]);
    });

    test("a description that speaks for the organization or states a belief", () => {
        expect(
            intentFaults("writing-x", skill("Use when we write a check")),
        ).toEqual([
            "description says 'we': it states when to load the skill, in the third person, not what the organization believes",
        ]);
        expect(
            intentFaults(
                "writing-x",
                skill("Use when writing a check by PRINCIPLE"),
            ),
        ).toEqual([
            "description says 'PRINCIPLE': it states when to load the skill, in the third person, not what the organization believes",
        ]);
        expect(
            intentFaults("writing-x", skill("Use when writing a weekly check")),
        ).toEqual([]);
    });

    test("fewer than two numbered rules is no procedure", () => {
        expect(
            intentFaults(
                "writing-x",
                skill("Use when writing a check of the tree", "1. Only.\n"),
            ),
        ).toEqual([
            "fewer than 2 numbered rules in Rules: a skill that holds no procedure is a principle (a line of AGENTS.md) or a check",
        ]);
    });

    test("the faults of several skills are sorted by name and carry it", () => {
        expect(
            skillsIntentFaults({
                "zeta-thing": GOOD,
                "writing-ok": GOOD,
                "alpha-thing": GOOD,
            }),
        ).toEqual([
            "alpha-thing: name 'alpha-thing' does not start with the activity as a gerund (writing-..., using-..., running-...)",
            "zeta-thing: name 'zeta-thing' does not start with the activity as a gerund (writing-..., using-..., running-...)",
        ]);
    });
});

import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import {
    intentFaults,
    skillsIntentFaults,
} from "../../src/lib/skill-intent.ts";
import { SHARED } from "../helpers/tree-roots.ts";

const directory = join(SHARED, "skills");
const skills = Object.fromEntries(
    readdirSync(directory)
        .toSorted()
        .map((name) => [
            name,
            readFileSync(join(directory, name, "SKILL.md"), "utf8"),
        ]),
);

const skill = (name: string, description: string, rules = 2): string =>
    `---\nname: ${name}\ndescription: "${description}"\n---\n\n## Rules\n\n${Array.from({ length: rules }, (_, i) => `${i + 1}. **Step.**`).join("\n")}\n`;

const GOOD = "Use when writing SQL for PostgreSQL: the types and the indexes.";

describe("the intent of a skill", () => {
    test("a skill of the right shape passes", () => {
        expect(intentFaults("writing-sql", skill("writing-sql", GOOD))).toEqual(
            [],
        );
    });

    test("a name that is not an activity is a fault", () => {
        expect(
            intentFaults("one-way-doors", skill("one-way-doors", GOOD)),
        ).toHaveLength(1);
    });

    test("a description that states a belief and not a task is a fault", () => {
        for (const bad of [
            "The organization designs in four orders.",
            "Use before any action that cannot be undone.",
            "Use when we believe in adopting before building.",
            "Use when a principle of design applies to every decision.",
        ])
            expect(
                intentFaults("designing", skill("designing", bad)).length,
            ).toBeGreaterThan(0);
    });

    test("a skill with no numbered rule is a principle, not a skill", () => {
        expect(
            intentFaults("designing", skill("designing", GOOD, 1)),
        ).toHaveLength(1);
    });

    test("a description over the limit of the format is a fault", () => {
        expect(
            intentFaults(
                "writing-sql",
                skill("writing-sql", `${GOOD} ${"x ".repeat(600)}`),
            ),
        ).toHaveLength(1);
    });
});

fitness("aSkillIsATaskWithAProcedure", {
    check: (input: Readonly<Record<string, string>>) =>
        skillsIntentFaults(input),
    conforming: skills,
    violating: {
        input: {
            "one-way-doors": skill("one-way-doors", "Use before any door."),
            "writing-sql": skill("writing-sql", GOOD),
        },
        violations: [
            "one-way-doors: name 'one-way-doors' does not start with the activity as a gerund (writing-..., using-..., running-...)",
            "one-way-doors: description does not start with 'Use when' followed by the task the agent is doing",
        ],
    },
});

import { describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import {
    GIT_HOOKS,
    LEGACY,
    nameOfTaskFile,
    taskNames,
    tasksOfMiseToml,
    verbFaults,
} from "../../src/lib/task-names.ts";
import { MONOREPO } from "../helpers/tree-roots.ts";

const names = taskNames(MONOREPO);

describe("task names", () => {
    test("the tree holds tasks", () => {
        expect(names.size).toBeGreaterThan(0);
        expect(GIT_HOOKS.size).toBeGreaterThan(0);
    });

    test("every verb the rule accepts, and what it rejects", () => {
        const none = new Set<string>();
        expect(
            verbFaults({
                names: new Set(["check", "naming:check", "pre-commit"]),
                legacy: none,
            }),
        ).toEqual([]);
        expect(
            verbFaults({ names: new Set(["affected"]), legacy: none }),
        ).toHaveLength(1);
        expect(
            verbFaults({ names: new Set(["metrics:series"]), legacy: none }),
        ).toHaveLength(1);
        expect(
            verbFaults({
                names: new Set(["check"]),
                legacy: new Set(["gone:task"]),
            }),
        ).toHaveLength(1);
    });

    test("a task is named by its place", () => {
        expect(nameOfTaskFile("shared/mise-tasks/setup/_default")).toBe(
            "setup",
        );
        expect(nameOfTaskFile("shared/mise-tasks/lots/show")).toBe("lots:show");
        expect(
            tasksOfMiseToml(
                "mise.toml",
                '[tasks."a:check"]\nrun = "x"\n[tools]\n',
            ),
        ).toEqual(["a:check"]);
        expect(tasksOfMiseToml("mise.toml", "[tools]\n")).toEqual([]);
    });
});

fitness("taskNamesUseAStandardVerb", {
    check: verbFaults,
    conforming: { names, legacy: LEGACY },
    violating: {
        input: { names: new Set(["affected"]), legacy: new Set<string>() },
        violations: [
            "affected: 'affected' is not an accepted verb; rename it <area>:<verb>[-<object>]",
        ],
    },
});

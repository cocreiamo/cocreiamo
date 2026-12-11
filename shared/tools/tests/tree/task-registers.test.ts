// The tasks of a folder are a register every lane adds to: one task per file of the folders its
// mise.toml includes, none in the mise.toml itself (requirement aRegisterEveryLaneAddsToHoldsOneEntryPerFile).
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { expect, test } from "vitest";

import {
    parseTomlText,
    taskFolderOf,
    taskRegisterFaults,
} from "../../../core/src/index.ts";
import { fitness } from "../../../core/src/testing.ts";

const MONOREPO = resolve(import.meta.dirname, "..", "..", "..", "..");

/** The root and every config root it lists. */
function folders(): string[] {
    const file = join(MONOREPO, "mise.toml");
    const parsed = parseTomlText(file, readFileSync(file, "utf8")) as {
        monorepo?: { config_roots?: string[] };
    };
    return ["", ...(parsed.monorepo?.config_roots ?? [])];
}

const real = Object.fromEntries(
    folders().map((folder) => [folder, taskFolderOf(MONOREPO, folder)]),
);

const includes = '[task_config]\nincludes = ["mise-tasks"]\n';

fitness("aRegisterEveryLaneAddsToHoldsOneEntryPerFile", {
    check: taskRegisterFaults,
    conforming: real,
    violating: {
        input: {
            "": {
                config: `${includes}[tasks."work:check"]\nrun = "x"\n[tasks."a:update"]\ntools = { jq = "1.8.2" }\nrun = "x"\n`,
                files: {
                    "mise-tasks/check.toml": '[check]\nrun = "x"\n',
                    "mise-tasks/work/index.toml":
                        '["work:index"]\nrun = "x"\n["work:next"]\nrun = "y"\n',
                },
            },
            shared: {
                config: includes,
                files: {
                    "mise-tasks/test.toml": '["test-coverage"]\nrun = "x"\n',
                },
            },
            anima: {
                config: '[tasks.check]\nrun = "x"\n',
                files: {},
            },
        },
        violations: [
            "mise.toml declares the task work:check, which belongs in mise-tasks/work/check.toml",
            "mise-tasks/work/index.toml holds 2 tasks, not one",
            "shared/mise-tasks/test.toml holds the task test-coverage, which belongs in shared/mise-tasks/test-coverage.toml",
        ],
    },
});

test("the folders whose tasks are one per file", () => {
    expect(
        Object.entries(real)
            .filter(([, folder]) => Object.keys(folder.files).length > 0)
            .map(([folder]) => folder)
            .toSorted(),
    ).toEqual(["", "architecture", "infrastructure", "shared"]);
});

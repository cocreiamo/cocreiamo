import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { afterEach, describe, expect, test } from "vitest";

import { miseTasks, taskFileOf } from "../src/mise-tasks.ts";

const made: string[] = [];
afterEach(() => {
    for (const dir of made.splice(0)) rmSync(dir, { recursive: true });
});

function folder(files: Record<string, string>): string {
    const root = mkdtempSync(join(tmpdir(), "mise-tasks-"));
    made.push(root);
    for (const [path, text] of Object.entries(files)) {
        mkdirSync(dirname(join(root, path)), { recursive: true });
        writeFileSync(join(root, path), text);
    }
    return root;
}

describe("the tasks of a folder", () => {
    test("are those of mise.toml and of every toml file below what it includes", () => {
        const root = folder({
            "mise.toml":
                '[task_config]\nincludes = ["mise-tasks"]\n[tasks.a]\nrun = "a"\n',
            "mise-tasks/b.toml": '[b]\nrun = "b"\n',
            "mise-tasks/c/d.toml": '["c:d"]\ndepends = ["b"]\n',
            "mise-tasks/c/run": "#!/bin/sh\n",
        });
        expect(miseTasks(root)).toEqual({
            a: { run: "a" },
            b: { run: "b" },
            "c:d": { depends: ["b"] },
        });
    });

    test("are only those of mise.toml without includes", () => {
        const root = folder({
            "mise.toml": '[tasks.a]\nrun = "a"\n',
            "mise-tasks/b.toml": '[b]\nrun = "b"\n',
        });
        expect(Object.keys(miseTasks(root))).toEqual(["a"]);
    });

    test("refuse a task declared twice, naming both files", () => {
        const root = folder({
            "mise.toml":
                '[task_config]\nincludes = ["mise-tasks"]\n[tasks.b]\nrun = "a"\n',
            "mise-tasks/b.toml": '[b]\nrun = "b"\n',
        });
        expect(() => miseTasks(root)).toThrow(/is also declared in/);
    });

    test("name the file of a task from its name", () => {
        expect(taskFileOf("work:index:check")).toBe("work/index/check.toml");
        expect(taskFileOf("check")).toBe("check.toml");
    });
});

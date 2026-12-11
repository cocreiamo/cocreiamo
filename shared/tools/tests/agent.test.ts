// The agent port (requirement agentTasksRunBehindOneAdapter): every task of shared/agents/tasks is read
// into one shape, and the adapter of Claude Code runs it headless with only the tools that read.
import { readdirSync } from "node:fs";
import { join, resolve } from "node:path";

import { describe, expect, test } from "vitest";

import { fakeRunner } from "../../core/tests/fake-runner.ts";
import {
    ADAPTERS,
    claudeCode,
    claudeCodeArguments,
    loadTask,
    MODEL,
    parseTask,
} from "../src/lib/agent.ts";

const MONOREPO = resolve(import.meta.dirname, "..", "..", "..");
const TASKS = join(MONOREPO, "shared", "agents", "tasks");
const task = parseTask(
    "review",
    "review.md",
    "---\ndescription: d\naccess: read\n---\n\nRead the change.\n",
);

describe("the agent port", () => {
    test("test_agent_tasks_run_behind_one_adapter", () => {
        const names = readdirSync(TASKS)
            .filter((file) => file.endsWith(".md"))
            .map((file) => file.slice(0, -3));
        expect(names).toContain("review");
        for (const name of names) {
            const loaded = loadTask(MONOREPO, name);
            expect(loaded.access, name).toBe("read");
            expect(loaded.prompt.length, name).toBeGreaterThan(0);
        }
        expect(Object.keys(ADAPTERS)).toEqual(["claude-code"]);

        const args = claudeCodeArguments(task);
        expect(args.slice(0, 7)).toEqual([
            "--print",
            "--output-format",
            "text",
            "--model",
            MODEL,
            "--permission-mode",
            "dontAsk",
        ]);
        expect(args.at(-1)).toBe("Read the change.");
        const tools = args[args.indexOf("--tools") + 1] ?? "";
        for (const writer of [
            "Edit",
            "Write",
            "WebFetch",
            "WebSearch",
            "NotebookEdit",
        ])
            expect(tools.split(","), writer).not.toContain(writer);
        const allowed = args[args.indexOf("--allowedTools") + 1] ?? "";
        expect(allowed).not.toMatch(/Bash\((?!git (diff|log|show|status):)/);

        const line = ["claude", ...args].join(" ");
        expect(
            claudeCode.run(
                task,
                "/r",
                fakeRunner({
                    [line]: { stdout: "## Advisory review\nNo findings.\n" },
                }),
            ),
        ).toBe("## Advisory review\nNo findings.\n");
    });

    test("test_agent_tasks_run_behind_one_adapter_a_failure_is_loud", () => {
        const line = ["claude", ...claudeCodeArguments(task)].join(" ");
        expect(() =>
            claudeCode.run(
                task,
                "/r",
                fakeRunner({ [line]: { status: 1, stderr: "denied" } }),
            ),
        ).toThrow("claude ended 1 on task review:\ndenied");
        expect(() =>
            claudeCode.run(
                task,
                "/r",
                fakeRunner({ [line]: { stdout: "  \n" } }),
            ),
        ).toThrow("claude gave no answer on task review");
        expect(() => claudeCode.run(task, "/r", fakeRunner({}))).toThrow(
            "claude ended 127",
        );
        expect(() =>
            parseTask(
                "Bad",
                "f.md",
                "---\naccess: read\ndescription: d\n---\nx",
            ),
        ).toThrow("f.md: name");
        expect(() =>
            parseTask(
                "a",
                "f.md",
                "---\naccess: write\ndescription: d\n---\nx",
            ),
        ).toThrow("f.md: access: must be read");
        expect(() =>
            parseTask(
                "a",
                "f.md",
                "---\naccess: read\ndescription: d\n---\n \n",
            ),
        ).toThrow("has no prompt");
        expect(() => parseTask("a", "f.md", "no front matter")).toThrow(
            "front matter",
        );
    });
});

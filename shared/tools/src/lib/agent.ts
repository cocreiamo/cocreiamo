// The agent port (`mise run agent:run -- <task>`): a versioned task of shared/agents/tasks is run by an
// agent CLI behind one adapter, the same locally and in CI. Claude Code headless is the adapter of
// today; another CLI is another value of `AgentAdapter` (decision
// 2026-12-11-mutation-testing-renovate-and-the-agent-port).
import { readFileSync } from "node:fs";
import { join } from "node:path";

import {
    FileError,
    fieldOf,
    parseYamlText,
    requiredString,
    splitFrontMatter,
} from "../../../core/src/index.ts";
import type { RunsACommand } from "../../../core/src/process.ts";

/** What an agent may do: `read` reads the repository and its history and writes nothing. */
export type Access = "read";

export interface AgentTask {
    readonly name: string;
    readonly description: string;
    readonly access: Access;
    readonly prompt: string;
}

/** The secret the adapter of Claude Code reads (shared/facts/secrets.cue, set `agentRun`). */
export const CLAUDE_CODE_SECRET = "CLAUDE_CODE_OAUTH_TOKEN";
/** The model every task runs with: Sonnet, the founder's choice for subagents. */
export const MODEL = "claude-sonnet-5-5";
/** A run that has not answered in this time is killed. */
export const TIMEOUT_MS = 20 * 60 * 1000;
export const TASK_NAME = /^[a-z][a-z0-9-]*$/;

/** The task `name`, read from `<root>/shared/agents/tasks/<name>.md`; fails with the file and the field. */
export function parseTask(name: string, file: string, text: string): AgentTask {
    if (!TASK_NAME.test(name))
        throw new FileError(file, "name", "must be lowercase words joined by -");
    const { front, body } = splitFrontMatter(file, text);
    const data = parseYamlText(file, front);
    if (data === null || typeof data !== "object" || Array.isArray(data))
        throw new FileError(file, "", "front matter is not a mapping");
    const field = fieldOf(file);
    const record = data as Record<string, unknown>;
    const access = requiredString(record, "access", field);
    if (access !== "read") throw field("access", "must be read");
    const prompt = body.trim();
    if (prompt === "") throw field("", "has no prompt after the front matter");
    return {
        name,
        description: requiredString(record, "description", field),
        access,
        prompt,
    };
}

export function taskFile(root: string, name: string): string {
    return join(root, "shared", "agents", "tasks", `${name}.md`);
}

export function loadTask(root: string, name: string): AgentTask {
    const file = taskFile(root, name);
    return parseTask(name, file, readFileSync(file, "utf8"));
}

/** One agent CLI: runs a task in `cwd` and returns the agent's final answer, or throws. */
export interface AgentAdapter {
    readonly program: string;
    run(task: AgentTask, cwd: string, runner: RunsACommand): string;
}

/** The tools of Claude Code an access allows: reading files and the git history, nothing that writes or reaches the network. */
const READ_TOOLS = ["Read", "Grep", "Glob", "Bash"];
const READ_COMMANDS = [
    "Bash(git diff:*)",
    "Bash(git log:*)",
    "Bash(git show:*)",
    "Bash(git status:*)",
];

/** The arguments of `claude` for a task: headless, one answer as text, only the tools its access allows, every other tool refused without asking. */
export function claudeCodeArguments(task: AgentTask): string[] {
    return [
        "--print",
        "--output-format",
        "text",
        "--model",
        MODEL,
        "--permission-mode",
        "dontAsk",
        "--tools",
        READ_TOOLS.join(","),
        "--allowedTools",
        ["Read", "Grep", "Glob", ...READ_COMMANDS].join(","),
        "--no-session-persistence",
        task.prompt,
    ];
}

export const claudeCode: AgentAdapter = {
    program: "claude",
    run(task, cwd, runner) {
        const result = runner.run(this.program, claudeCodeArguments(task), {
            cwd,
            timeout: TIMEOUT_MS,
            maxBuffer: 64 * 1024 * 1024,
        });
        if (result.error !== undefined)
            throw new Error(
                `${this.program} could not run task ${task.name}: ${result.error.message}`,
            );
        if (result.status !== 0)
            throw new Error(
                `${this.program} ended ${String(result.status)} on task ${task.name}:\n${result.stderr}`,
            );
        const answer = result.stdout.trim();
        if (answer === "")
            throw new Error(
                `${this.program} gave no answer on task ${task.name}`,
            );
        return `${answer}\n`;
    },
};

/** The adapters by name; the default is the first. */
export const ADAPTERS = { "claude-code": claudeCode } as const;
export type AdapterName = keyof typeof ADAPTERS;

export function isAdapterName(value: string): value is AdapterName {
    return Object.hasOwn(ADAPTERS, value);
}

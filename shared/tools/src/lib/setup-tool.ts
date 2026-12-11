// Install and check the adapters of the neutral hooks (hooks/README.md).
//
// Two adapters are installed in a project: the git hooks, by the manager (`lefthook install`,
// checked by `lefthook check-install`), and the entry of Claude Code's PreToolUse hook on Bash in
// `.claude/settings.json` (committed, shared by every clone and worktree), which names the adapter
// script of this repository. What the entry is, how it is merged and when it has drifted are
// functions of their inputs; the tests feed them deliberately wrong settings.
import { commandRunner } from "../../../core/src/process.ts";
import {
    existsSync,
    mkdirSync,
    readFileSync,
    statSync,
    writeFileSync,
} from "node:fs";
import { dirname, join, relative, resolve } from "node:path";

import { FileError, parseJsonText } from "../../../core/src/index.ts";
import { EXCLUDED, sparseDirectories } from "./worktrees.ts";

/** The shared folder this file belongs to. */
export const SHARED = resolve(import.meta.dirname, "../../..");
/** The adapter script, from the shared folder: a script that `node` runs. */
export const ADAPTER = "tools/src/bin/hook-pre-bash.ts";
export const SETTINGS = ".claude/settings.json";

/** The settings of the project: only the hooks are read here, every other key is kept as it is. */
export type Settings = Readonly<Record<string, unknown>>;

interface HookEntry {
    readonly matcher: "Bash";
    readonly hooks: readonly {
        readonly type: "command";
        readonly command: string;
    }[];
}

function isRecord(value: unknown): value is Record<string, unknown> {
    return typeof value === "object" && value !== null && !Array.isArray(value);
}

/** The command of the entry: node running the adapter script, by a path from the project directory that Claude Code names in CLAUDE_PROJECT_DIR (the repository itself, or its `shared/` pointer). */
export function adapterCommand(
    project: string,
    shared: string = SHARED,
): string {
    const path = relative(resolve(project), join(shared, ADAPTER));
    return `node "$CLAUDE_PROJECT_DIR"/${path}`;
}

function entry(command: string): HookEntry {
    return { matcher: "Bash", hooks: [{ type: "command", command }] };
}

function groupsOf(settings: Settings): unknown[] {
    const hooks = settings["hooks"];
    const groups = isRecord(hooks) ? hooks["PreToolUse"] : undefined;
    return Array.isArray(groups) ? groups : [];
}

export function hasEntry(settings: Settings, command: string): boolean {
    return groupsOf(settings).some(
        (group) =>
            isRecord(group) &&
            group["matcher"] === "Bash" &&
            Array.isArray(group["hooks"]) &&
            group["hooks"].some(
                (hook: unknown) =>
                    isRecord(hook) &&
                    Object.keys(hook).length === 2 &&
                    hook["type"] === "command" &&
                    hook["command"] === command,
            ),
    );
}

/** The settings with the entry added once; everything else is left as it is. */
export function merged(settings: Settings, command: string): Settings {
    if (hasEntry(settings, command)) return settings;
    const result: Record<string, unknown> = structuredClone({ ...settings });
    const hooks = isRecord(result["hooks"]) ? result["hooks"] : {};
    const groups = Array.isArray(hooks["PreToolUse"])
        ? hooks["PreToolUse"]
        : [];
    result["hooks"] = { ...hooks, PreToolUse: [...groups, entry(command)] };
    return result;
}

/** What no longer matches: the entry is missing or names another command, or the adapter it names is not a file. */
export function claudeDrift(
    settings: Settings,
    command: string,
    adapterPath: string,
): string[] {
    const faults: string[] = [];
    if (!hasEntry(settings, command))
        faults.push(
            `${SETTINGS} does not hold the entry that calls ${command}`,
        );
    if (!(existsSync(adapterPath) && statSync(adapterPath).isFile()))
        faults.push(`${adapterPath} is not a file`);
    return faults;
}

/** The settings of a file, or none when the file is absent. */
export function readSettings(path: string): Settings {
    if (!existsSync(path)) return {};
    const parsed = parseJsonText(path, readFileSync(path, "utf8"));
    if (!isRecord(parsed))
        throw new FileError(path, "", "is not a JSON object");
    return parsed;
}

/** Writes the entry into the settings of the project if it is not there, and returns its command. */
export function installClaude(
    project: string,
    shared: string = SHARED,
): string {
    const command = adapterCommand(project, shared);
    const path = join(project, SETTINGS);
    const settings = readSettings(path);
    const result = withSparsePaths(
        merged(settings, command),
        sparsePathsFor(topLevelDirectories(project)),
    );
    if (result !== settings) {
        mkdirSync(dirname(path), { recursive: true });
        writeFileSync(path, `${JSON.stringify(result, null, 2)}\n`);
    }
    return command;
}

/**
 * The folders Claude Code checks out in a worktree it makes (`worktree.sparsePaths`): every tracked
 * top-level folder but the excluded, only in a project that has one of them; none otherwise.
 */
export function sparsePathsFor(
    topLevel: readonly string[],
    excluded: readonly string[] = EXCLUDED,
): string[] | undefined {
    return topLevel.some((d) => excluded.includes(d))
        ? sparseDirectories(topLevel, excluded)
        : undefined;
}

function sparsePathsOf(settings: Settings): unknown {
    const worktree = settings["worktree"];
    return isRecord(worktree) ? worktree["sparsePaths"] : undefined;
}

/** The settings with `worktree.sparsePaths` set to the paths; everything else is left as it is. */
export function withSparsePaths(
    settings: Settings,
    paths: readonly string[] | undefined,
): Settings {
    if (
        paths === undefined ||
        JSON.stringify(sparsePathsOf(settings)) === JSON.stringify(paths)
    )
        return settings;
    const result: Record<string, unknown> = structuredClone({ ...settings });
    const worktree = isRecord(result["worktree"]) ? result["worktree"] : {};
    result["worktree"] = { ...worktree, sparsePaths: [...paths] };
    return result;
}

/** A fault when the committed `worktree.sparsePaths` is not the list the tree asks for (a top-level folder added or removed). */
export function sparseDrift(
    settings: Settings,
    paths: readonly string[] | undefined,
): string[] {
    if (paths === undefined) return [];
    return JSON.stringify(sparsePathsOf(settings)) === JSON.stringify(paths)
        ? []
        : [
              `${SETTINGS} worktree.sparsePaths is not ${JSON.stringify(paths)}, every top-level folder but ${EXCLUDED.join(", ")}`,
          ];
}

/** The tracked top-level folders of the project; none when it is not a git repository. */
export function topLevelDirectories(project: string): string[] {
    const result = commandRunner.run(
        "git",
        ["-C", project, "ls-tree", "-d", "--name-only", "HEAD"],
        {},
    );
    if (result.status !== 0) return [];
    return result.stdout.split("\n").filter((d) => d !== "");
}

/** Runs lefthook in the project and returns its exit status. */
export function runLefthook(project: string, ...args: string[]): number {
    const result = commandRunner.run("lefthook", args, {
        cwd: project,
        stdio: "inherit",
    });
    return result.status ?? 1;
}

/** The top of the working tree that holds the current directory, or the current directory. */
export function projectDirectory(): string {
    const top = commandRunner.run("git", ["rev-parse", "--show-toplevel"], {});
    return resolve(top.status === 0 ? top.stdout.trim() || "." : ".");
}

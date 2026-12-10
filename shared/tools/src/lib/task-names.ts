// The name of every task of a mise configuration or a mise-tasks folder starts with a standard verb, so a
// person guesses it: <area>:<verb>[-<object>].
import { readdirSync, readFileSync, statSync } from "node:fs";
import { basename, extname, join, relative, sep } from "node:path";

import { FileError } from "../../../core/src/errors.ts";
import { parseTomlText } from "../../../core/src/load.ts";

export const VERBS: ReadonlySet<string> = new Set([
    "apply",
    "assemble",
    "bootstrap",
    "build",
    "check",
    "claim",
    "classify",
    "clean",
    "close",
    "deploy",
    "dispatch",
    "draft",
    "export",
    "fetch",
    "format",
    "gate",
    "generate",
    "index",
    "install",
    "lint",
    "plan",
    "post",
    "prepare",
    "promote",
    "release",
    "report",
    "run",
    "scan",
    "set",
    "setup",
    "show",
    "test",
    "tidy",
    "trace",
    "update",
    "view",
]);
export const GIT_HOOKS: ReadonlySet<string> = new Set([
    "pre-commit",
    "commit-msg",
    "pre-push",
    "post-merge",
]);
/** Names given before the rule, each renamed in a later change; the list only shrinks. */
export const LEGACY: ReadonlySet<string> = new Set([
    // The tasks of the typed commands of the workflows, named for what the command does; each is renamed to a standard verb in a later change.
    "ci:cache-key",
    "ci:stop-bazel",
    "copy",
    "due:records",
    "git:regenerate",
    "metrics:week",
    "pipeline:comment-plan",
    "pipeline:detect-handover",
    "pipeline:summarize",
    "pull-request:adopt",
    "release:copy",
    "release:describe",
    "release:sign",
    "review:records",
    "worker:rollback",
    "worker:smoke",
    "zap:list-targets",
    "lots:cost",
    "lots:status",
    "metrics:series",
    "metrics:series-check",
    "model:matrix",
    "pipeline:apps",
    "pipeline:drift-report",
    "pipeline:handover",
    "pipeline:heartbeat",
    "pipeline:leak-check",
    "requirements:language",
    "work:next",
    "work:trailers",
]);
export const SKIPPED: ReadonlySet<string> = new Set([
    "third_party",
    "node_modules",
    ".cache",
    ".worktrees",
    ".git",
    ".claude",
]);

export interface TaskNames {
    readonly names: ReadonlySet<string>;
    readonly legacy: ReadonlySet<string>;
}

export function verbFaults(input: TaskNames): string[] {
    const faults: string[] = [];
    for (const name of [...input.names].toSorted()) {
        if (GIT_HOOKS.has(name) || input.legacy.has(name)) continue;
        const verb = (name.split(":").at(-1) ?? "").split("-")[0] ?? "";
        if (!VERBS.has(verb))
            faults.push(
                `${name}: '${verb}' is not an accepted verb; rename it <area>:<verb>[-<object>]`,
            );
    }
    for (const name of [...input.legacy].toSorted())
        if (!input.names.has(name))
            faults.push(
                `${name}: listed as legacy but no task has this name; remove it from LEGACY`,
            );
    return faults;
}

/** The tasks a `mise.toml` declares under `[tasks]`. */
export function tasksOfMiseToml(file: string, text: string): string[] {
    const parsed = parseTomlText(file, text);
    if (typeof parsed !== "object" || parsed === null || Array.isArray(parsed))
        throw new FileError(file, "", "is not a table");
    const tasks = (parsed as Record<string, unknown>)["tasks"];
    if (tasks === undefined) return [];
    if (typeof tasks !== "object" || tasks === null || Array.isArray(tasks))
        throw new FileError(file, "tasks", "is not a table");
    return Object.keys(tasks);
}

/** The name of a file task: the path below `mise-tasks/`, joined by colons, `_default` naming its folder. */
export function nameOfTaskFile(relativePath: string): string | undefined {
    const parts = relativePath.split(sep);
    const at = parts.indexOf("mise-tasks");
    if (at < 0) return undefined;
    const inner = parts.slice(at + 1);
    if (inner.length === 0) return undefined;
    if (inner.at(-1) === "_default") inner.pop();
    return inner.join(":");
}

function walk(directory: string, visit: (path: string) => void): void {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        if (entry.isDirectory()) {
            if (!SKIPPED.has(entry.name))
                walk(join(directory, entry.name), visit);
        } else if (entry.isFile() || entry.isSymbolicLink()) {
            visit(join(directory, entry.name));
        }
    }
}

/** Every task name of the configurations and the task folders under `root`. */
export function taskNames(root: string): Set<string> {
    const names = new Set<string>();
    walk(root, (path) => {
        const name = basename(path);
        const below = relative(root, path);
        if (name === "mise.toml") {
            for (const task of tasksOfMiseToml(
                path,
                readFileSync(path, "utf8"),
            ))
                names.add(task);
        } else if (
            below.split(sep).includes("mise-tasks") &&
            extname(name) === "" &&
            statSync(path).isFile()
        ) {
            const task = nameOfTaskFile(below);
            if (task !== undefined) names.add(task);
        }
    });
    return names;
}

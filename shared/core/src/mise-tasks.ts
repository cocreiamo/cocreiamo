// The tasks of a folder as mise reads them: the [tasks] of its mise.toml, then every `.toml` file
// below each path its `task_config.includes` names, whose top-level tables are tasks
// (https://mise.jdx.dev/tasks/task-configuration.html, read 2026-12-11). One task per file, at the
// path its name gives (requirement aRegisterEveryLaneAddsToHoldsOneEntryPerFile), so two changes
// that add different tasks never edit the same file.
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { join, relative, sep } from "node:path";

import { FileError } from "./errors.ts";
import { parseTomlText } from "./load.ts";

/** A task table, as far as a reader goes: mise validates the fields. */
export type MiseTask = Readonly<Record<string, unknown>>;

function table(
    file: string,
    field: string,
    value: unknown,
): Record<string, unknown> {
    if (typeof value !== "object" || value === null || Array.isArray(value))
        throw new FileError(file, field, "is not a table");
    return value as Record<string, unknown>;
}

function tomlFilesBelow(path: string): string[] {
    if (!statSync(path).isDirectory())
        return path.endsWith(".toml") ? [path] : [];
    return readdirSync(path, { withFileTypes: true })
        .toSorted((a, b) => a.name.localeCompare(b.name))
        .flatMap((entry) => tomlFilesBelow(join(path, entry.name)));
}

/** The paths, from `folder`, that the `task_config.includes` of its mise.toml names. */
export function taskIncludes(file: string, text: string): string[] {
    const config = table(file, "", parseTomlText(file, text))["task_config"];
    if (config === undefined) return [];
    const includes = table(file, "task_config", config)["includes"];
    if (includes === undefined) return [];
    if (
        !Array.isArray(includes) ||
        includes.some((entry) => typeof entry !== "string")
    )
        throw new FileError(
            file,
            "task_config.includes",
            "must be a list of paths",
        );
    return includes as string[];
}

/** The tasks of `folder`, by name; a name declared twice fails with both files. */
export function miseTasks(folder: string): Record<string, MiseTask> {
    const config = join(folder, "mise.toml");
    const text = readFileSync(config, "utf8");
    const tasks: Record<string, MiseTask> = {};
    const from: Record<string, string> = {};
    const add = (file: string, field: string, entries: unknown): void => {
        for (const [name, task] of Object.entries(
            table(file, field, entries),
        )) {
            const where = from[name];
            if (where !== undefined)
                throw new FileError(file, name, `is also declared in ${where}`);
            tasks[name] = table(
                file,
                field === "" ? name : `${field}.${name}`,
                task,
            );
            from[name] = file;
        }
    };
    const own = table(config, "", parseTomlText(config, text))["tasks"];
    if (own !== undefined) add(config, "tasks", own);
    for (const include of taskIncludes(config, text)) {
        const path = join(folder, include);
        if (!existsSync(path)) continue;
        for (const file of tomlFilesBelow(path))
            add(file, "", parseTomlText(file, readFileSync(file, "utf8")));
    }
    return tasks;
}

/** The file, from the folder of the included tasks, that holds the task `name`: `a:b:c` is `a/b/c.toml`. */
export function taskFileOf(name: string): string {
    return `${name.split(":").join("/")}.toml`;
}

/** A folder of the monorepo as the register check reads it: its `mise.toml` and the `.toml` files of what it includes, by path from the folder with `/`. */
export interface TaskFolder {
    readonly config: string;
    readonly files: Readonly<Record<string, string>>;
}

/**
 * The faults of the registers of tasks (requirement aRegisterEveryLaneAddsToHoldsOneEntryPerFile): in a
 * folder whose `mise.toml` includes task files, a task in the `mise.toml` itself that pins no tools of its own, a file that holds
 * other than one task, and a task in a file other than the one its name gives. `folders` is {folder: it}.
 */
export function taskRegisterFaults(
    folders: Readonly<Record<string, TaskFolder>>,
): string[] {
    const faults: string[] = [];
    for (const [folder, { config, files }] of Object.entries(folders).toSorted(
        ([a], [b]) => a.localeCompare(b),
    )) {
        const at = (path: string): string =>
            folder === "" ? path : `${folder}/${path}`;
        const includes = taskIncludes(at("mise.toml"), config);
        if (includes.length === 0) continue;
        const own = table(
            at("mise.toml"),
            "",
            parseTomlText(at("mise.toml"), config),
        )["tasks"];
        if (own !== undefined)
            for (const [name, task] of Object.entries(
                table(at("mise.toml"), "tasks", own),
            ))
                // Renovate reads the tools a task pins only from mise.toml (skills/using-renovate/SKILL.md, rule 5).
                if (!("tools" in table(at("mise.toml"), `tasks.${name}`, task)))
                    faults.push(
                        `${at("mise.toml")} declares the task ${name}, which belongs in ${at(`${includes[0] ?? ""}/${taskFileOf(name)}`)}`,
                    );
        for (const [path, text] of Object.entries(files).toSorted(([a], [b]) =>
            a.localeCompare(b),
        )) {
            const include = includes.find((entry) =>
                path.startsWith(`${entry}/`),
            );
            if (include === undefined) continue;
            const where = at(path);
            const names = Object.keys(
                table(where, "", parseTomlText(where, text)),
            );
            if (names.length !== 1) {
                faults.push(`${where} holds ${names.length} tasks, not one`);
                continue;
            }
            const wanted = `${include}/${taskFileOf(names[0] ?? "")}`;
            if (wanted !== path)
                faults.push(
                    `${where} holds the task ${names[0]}, which belongs in ${at(wanted)}`,
                );
        }
    }
    return faults;
}

/** The folder `folder` of `root` as `taskRegisterFaults` reads it. */
export function taskFolderOf(root: string, folder: string): TaskFolder {
    const base = join(root, folder);
    const file = join(base, "mise.toml");
    const config = readFileSync(file, "utf8");
    const files: Record<string, string> = {};
    for (const include of taskIncludes(file, config)) {
        const path = join(base, include);
        if (!existsSync(path)) continue;
        for (const found of tomlFilesBelow(path))
            files[relative(base, found).split(sep).join("/")] = readFileSync(
                found,
                "utf8",
            );
    }
    return { config, files };
}

/** The `.toml` files below `directory`, as {path from it with `/`: text}. */
export function taskFilesOf(directory: string): Record<string, string> {
    if (!existsSync(directory)) return {};
    return Object.fromEntries(
        tomlFilesBelow(directory).map((file) => [
            relative(directory, file).split(sep).join("/"),
            readFileSync(file, "utf8"),
        ]),
    );
}

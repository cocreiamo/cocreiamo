// What the tests that read the repository share: where the folder and the monorepo are, and the files of each.
import { execFileSync } from "../../../../shared/core/src/process.ts";
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { join, relative } from "node:path";

import {
    parseTomlText,
    parseYamlText,
} from "../../../../shared/core/src/index.ts";
import { INFRASTRUCTURE, MONOREPO } from "../../src/paths.ts";

export { INFRASTRUCTURE, MONOREPO };

export const read = (path: string): string => readFileSync(path, "utf8");
export const inFolder = (name: string): string =>
    read(join(INFRASTRUCTURE, name));
export const toml = (path: string): Record<string, unknown> =>
    parseTomlText(path, read(path)) as Record<string, unknown>;
export const yamlOf = (path: string): unknown =>
    parseYamlText(path, read(path));

/** Every file under `directory`, outside the cache, as absolute paths. */
export function filesUnder(
    directory: string,
    skip: readonly string[] = [".cache", "node_modules"],
): string[] {
    const found: string[] = [];
    if (!existsSync(directory)) return found;
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        if (skip.includes(entry.name)) continue;
        const path = join(directory, entry.name);
        if (entry.isDirectory()) found.push(...filesUnder(path, skip));
        else found.push(path);
    }
    return found.toSorted();
}

/** Files of the folder, tracked or not ignored, as {name: text}; the text files only. */
export function repositoryTexts(
    root: string = INFRASTRUCTURE,
): Record<string, string> {
    const listed = execFileSync(
        "git",
        ["ls-files", "--cached", "--others", "--exclude-standard", "-z"],
        { cwd: root, encoding: "utf8", maxBuffer: 256 * 1024 * 1024 },
    );
    const found: Record<string, string> = {};
    for (const name of listed.split("\0").filter(Boolean)) {
        const path = join(root, name);
        if (!existsSync(path) || !statSync(path).isFile()) continue;
        const buffer = readFileSync(path);
        if (buffer.includes(0)) continue;
        found[name] = buffer.toString("utf8");
    }
    // The work records of this folder live in the one backlog of the monorepo, marked `scope: infrastructure`.
    const work = join(MONOREPO, "work");
    for (const file of existsSync(work) ? readdirSync(work).toSorted() : []) {
        if (!file.endsWith(".md")) continue;
        const text = read(join(work, file));
        if (text.includes("\nscope: infrastructure\n"))
            found[`work/${file}`] = text;
    }
    return found;
}

/** The OpenTofu files of the units, as {path from the folder: text}. */
export function unitTexts(): Record<string, string> {
    return Object.fromEntries(
        filesUnder(INFRASTRUCTURE)
            .filter((file) => file.endsWith(".tf"))
            .map((file) => [relative(INFRASTRUCTURE, file), read(file)]),
    );
}

export function run(
    command: string,
    args: readonly string[],
    cwd: string = INFRASTRUCTURE,
) {
    try {
        const stdout = execFileSync(command, [...args], {
            cwd,
            encoding: "utf8",
            stdio: ["ignore", "pipe", "pipe"],
        });
        return { status: 0, output: stdout };
    } catch (error) {
        const failure = error as {
            status?: number;
            stdout?: string;
            stderr?: string;
        };
        return {
            status: failure.status ?? 1,
            output: `${failure.stdout ?? ""}${failure.stderr ?? ""}`,
        };
    }
}

export function throwaway(path: string): string[] {
    execFileSync("git", ["init", "-q", "-b", "main", path]);
    return [
        "-c",
        "user.email=t@example.org",
        "-c",
        "user.name=t",
        "-c",
        "commit.gpgsign=false",
    ];
}

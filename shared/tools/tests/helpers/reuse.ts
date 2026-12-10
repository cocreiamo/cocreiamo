// REUSE lint, run from the image mise.toml pins (REUSE_IMAGE): the tool is Python and the monorepo
// installs none, so the image of the REUSE project is the one way it runs, here as in licenses:check.
import { isAbsolute, resolve } from "node:path";

import { runTool, type ToolResult } from "./run-tool.ts";

export function reuseImage(): string {
    const image = process.env["REUSE_IMAGE"];
    if (image === undefined || image === "")
        throw new Error(
            "REUSE_IMAGE is not set: run the tests through mise, which declares it in mise.toml",
        );
    return image;
}

/** The absolute path git answers to `args` in `cwd`, or nothing outside a repository. */
function gitPath(cwd: string, args: readonly string[]): string | undefined {
    const result = runTool("git", args, cwd);
    const path = result.stdout.trim();
    if (result.status !== 0 || path === "") return undefined;
    return isAbsolute(path) ? path : resolve(cwd, path);
}

/** The directories the image must see: the repository around `cwd` (or `cwd` alone), and the git directory of a worktree, which lives outside it. */
function mounts(cwd: string): string[] {
    const top = gitPath(cwd, ["rev-parse", "--show-toplevel"]) ?? cwd;
    const common = gitPath(cwd, ["rev-parse", "--git-common-dir"]);
    return common === undefined || common.startsWith(`${top}/`)
        ? [top]
        : [top, common];
}

/** `reuse <options> lint <args>` run in `cwd`, each directory mounted at its own path, so the root REUSE finds and the paths it prints are those of this machine. */
export function reuseLint(
    cwd: string,
    args: readonly string[] = [],
    options: readonly string[] = [],
): ToolResult {
    const user = `${process.getuid?.() ?? 0}:${process.getgid?.() ?? 0}`;
    return runTool(
        "docker",
        [
            "run",
            "--rm",
            "--user",
            user,
            ...mounts(cwd).flatMap((path) => ["--volume", `${path}:${path}`]),
            "--workdir",
            cwd,
            reuseImage(),
            ...options,
            "lint",
            ...args,
        ],
        cwd,
    );
}

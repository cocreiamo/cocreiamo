// Mirroring a component to its public repository with Copybara (`copy.bara.sky` at the root), and
// importing the pull requests a maintainer labelled there. These were the shell tasks
// `components:update-mirror` and `components:update-imports`; the token reaches git through the
// environment of the process only: never a file, never a command line.
import { capture, FileError, parseJsonText } from "../../../core/src/index.ts";
import { findOnPath, gitTokenEnvironment, statusOf } from "./run.ts";

export const COMMITTER = [
    "--git-committer-name",
    "Cocreiamo Mirror",
    "--git-committer-email",
    "info@cocreiamo.com",
] as const;
/** Copybara exits with 4 when there is nothing new: the mirror already holds the same files. */
export const NOTHING_TO_DO = 4;

export interface CopybaraRun {
    readonly root: string;
    readonly jar: string;
    readonly args: readonly string[];
    readonly env: Readonly<Record<string, string>>;
}

export function repositoryRoot(): string {
    return capture("git", ["rev-parse", "--show-toplevel"]).trim();
}

export function copybaraJar(): string {
    const jar = findOnPath("copybara_deploy.jar");
    if (jar === undefined)
        throw new Error("copybara_deploy.jar is not on the path");
    return jar;
}

/** Runs Copybara with the output of this process and returns its exit status. */
export function runCopybara(run: CopybaraRun): number {
    return statusOf("java", ["-jar", run.jar, "migrate", ...run.args], {
        env: run.env,
    });
}

/** The arguments of `migrate` for a workflow: the configuration, its name, the pull request if any, the committer and the output root. */
export function migrateArguments(
    root: string,
    workflow: string,
    options: { readonly force?: boolean; readonly pullRequest?: string } = {},
): string[] {
    return [
        `${root}/copy.bara.sky`,
        workflow,
        ...(options.pullRequest === undefined ? [] : [options.pullRequest]),
        ...(options.force === true ? ["--force"] : []),
        ...COMMITTER,
        "--output-root",
        `${root}/.cache/copybara`,
    ];
}

export function updateMirror(
    folder: string,
    token: string | undefined,
): number {
    const root = repositoryRoot();
    const code = runCopybara({
        root,
        jar: copybaraJar(),
        args: migrateArguments(root, folder, { force: true }),
        env:
            token === undefined || token === ""
                ? {}
                : gitTokenEnvironment(token),
    });
    if (code === NOTHING_TO_DO) {
        console.log(
            `${folder}: nothing to push, the mirror already holds the same files`,
        );
        return 0;
    }
    return code;
}

// ---- the pull requests of the mirror ----------------------------------------------------------

function list(
    file: string,
    parsed: unknown,
): readonly Record<string, unknown>[] {
    if (!Array.isArray(parsed)) throw new FileError(file, "", "is not a list");
    return parsed.map((item) => {
        if (item === null || typeof item !== "object" || Array.isArray(item))
            throw new FileError(file, "", "holds an item that is not a table");
        return item as Record<string, unknown>;
    });
}

function ghJson(
    args: readonly string[],
    env: Readonly<Record<string, string>>,
): unknown {
    return parseJsonText(`gh ${args.join(" ")}`, capture("gh", args, { env }));
}

/** The numbers of the open pull requests of `mirror` that carry the label `import`. */
export function labelledPullRequests(
    mirror: string,
    env: Readonly<Record<string, string>>,
): number[] {
    const args = [
        "pr",
        "list",
        "--repo",
        mirror,
        "--label",
        "import",
        "--state",
        "open",
        "--json",
        "number",
    ];
    return list("gh pr list", ghJson(args, env)).flatMap((pr) =>
        typeof pr["number"] === "number" ? [pr["number"]] : [],
    );
}

/** The state and address of the latest pull request of the monorepo whose head is `branch`, or undefined when there is none. */
export function monorepoPullRequest(
    branch: string,
    env: Readonly<Record<string, string>>,
): { readonly state: string; readonly url: string } | undefined {
    const args = [
        "pr",
        "list",
        "--repo",
        "cocreiamo/cocreiamo",
        "--head",
        branch,
        "--state",
        "all",
        "--json",
        "state,url",
    ];
    const [first] = list("gh pr list", ghJson(args, env));
    const state = first?.["state"];
    const url = first?.["url"];
    return typeof state === "string" && typeof url === "string"
        ? { state, url }
        : undefined;
}

export function announcement(url: string): string {
    return `Imported into the monorepo, where every change is made and reviewed: ${url}. This pull request is closed when that one merges.`;
}

/** Imports the labelled pull requests of the mirror of `folder` into the monorepo, and closes those already merged there. */
export function updateImports(folder: string, token: string): void {
    const root = repositoryRoot();
    const mirror = `cocreiamo/${folder}`;
    const jar = copybaraJar();
    // The token reaches git and Copybara through the environment of this process's children only.
    const env: Record<string, string> = {
        ...gitTokenEnvironment(token),
        GH_TOKEN: token,
        GITHUB_TOKEN: token,
    };
    for (const number of labelledPullRequests(mirror, env)) {
        const branch = `import/${folder}-pr-${String(number)}`;
        const imported = monorepoPullRequest(branch, env);
        // Merged in the monorepo: the mirror carries it, so the outside pull request closes.
        if (imported?.state === "MERGED") {
            capture(
                "gh",
                [
                    "pr",
                    "close",
                    String(number),
                    "--repo",
                    mirror,
                    "--comment",
                    `Merged in the monorepo as ${imported.url}; the mirror carries it. Thank you.`,
                ],
                { env },
            );
            continue;
        }
        const code = runCopybara({
            root,
            jar,
            args: migrateArguments(root, `${folder}-import`, {
                pullRequest: String(number),
            }),
            env,
        });
        // Copybara exits with 4 when the pull request on the monorepo already holds the change.
        if (code !== 0 && code !== NOTHING_TO_DO) {
            console.error(
                `${mirror}#${String(number)}: the import failed with ${String(code)}`,
            );
            continue;
        }
        const url = monorepoPullRequest(branch, env)?.url;
        // One comment, edited at each run: the last comment of the token on that pull request.
        if (url !== undefined)
            capture(
                "gh",
                [
                    "pr",
                    "comment",
                    String(number),
                    "--repo",
                    mirror,
                    "--edit-last",
                    "--create-if-none",
                    "--body",
                    announcement(url),
                ],
                { env },
            );
    }
}

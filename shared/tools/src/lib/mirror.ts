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
/** The comment that says a pull request is imported; its presence stops a second comment. */
export const IMPORTED_MARKER = "<!-- imported-into-the-monorepo -->";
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

/** A field of the first pull request of the monorepo whose head is `branch`, or "" when there is none. */
export function monorepoPullRequestField(
    branch: string,
    field: "state" | "url",
    env: Readonly<Record<string, string>>,
): string {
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
        field,
    ];
    const [first] = list("gh pr list", ghJson(args, env));
    const value = first?.[field];
    return typeof value === "string" ? value : "";
}

/** Whether the pull request already carries the comment that says it is imported. */
export function alreadyAnnounced(
    mirror: string,
    number: number,
    env: Readonly<Record<string, string>>,
): boolean {
    const args = [
        "pr",
        "view",
        String(number),
        "--repo",
        mirror,
        "--json",
        "comments",
    ];
    const view = ghJson(args, env);
    const comments =
        (view !== null && typeof view === "object"
            ? (view as Record<string, unknown>)["comments"]
            : undefined) ?? [];
    return (
        Array.isArray(comments) &&
        comments.some((comment) => {
            const body = (comment as Record<string, unknown> | null)?.["body"];
            return typeof body === "string" && body.includes(IMPORTED_MARKER);
        })
    );
}

export function announcement(url: string): string {
    return `${IMPORTED_MARKER}\nImported into the monorepo, where every change is made and reviewed: ${url}. This pull request is closed when that one merges.`;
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
        // Merged in the monorepo: the mirror carries it, so the outside pull request closes.
        if (monorepoPullRequestField(branch, "state", env) === "MERGED") {
            capture(
                "gh",
                [
                    "pr",
                    "close",
                    String(number),
                    "--repo",
                    mirror,
                    "--comment",
                    `Merged in the monorepo as ${monorepoPullRequestField(branch, "url", env)}; the mirror carries it. Thank you.`,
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
        const url = monorepoPullRequestField(branch, "url", env);
        if (url !== "" && !alreadyAnnounced(mirror, number, env))
            capture(
                "gh",
                [
                    "pr",
                    "comment",
                    String(number),
                    "--repo",
                    mirror,
                    "--body",
                    announcement(url),
                ],
                { env },
            );
    }
}

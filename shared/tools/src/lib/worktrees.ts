// The lifecycle of worktrees, local branches and the disk they use (decision
// 2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget). Every decision is a
// function of the facts it is given (the clock included); the commands only gather facts and act.
import { existsSync, readdirSync, readFileSync, rmSync } from "node:fs";
import { homedir } from "node:os";
import { join, resolve } from "node:path";

import type { RunsACommand } from "../../../core/src/process.ts";

export const LIMITS = {
    maxDaysLocalBranchWithoutPullRequest: 7,
    maxGigabytesOfWorktreesAndCaches: 60,
} as const;
export const EXCLUDED: readonly string[] = ["third_party"];
export const MARKER = "cocreiamo.sparse";
const CLAUDE_LOCK = /^claude agent \S+ \(pid (\d+)/;

/** The directories a cone checkout keeps: every tracked top-level directory but the excluded. */
export const sparseDirectories = (
    topLevel: readonly string[],
    excluded: readonly string[] = EXCLUDED,
): string[] => topLevel.filter((d) => !excluded.includes(d)).toSorted();

/** Only the lock Claude Code takes for an agent, and only when that agent's process is gone. */
export function unlockable(
    reason: string,
    alive: (pid: number) => boolean,
): boolean {
    const match = CLAUDE_LOCK.exec(reason);
    return match?.[1] !== undefined && !alive(Number(match[1]));
}

export interface Facts {
    readonly current?: boolean;
    readonly prState?: string | undefined;
    readonly upstreamGone?: boolean;
    readonly onRemote?: boolean;
    readonly clean?: boolean;
    readonly locked?: string | null | undefined;
    /** Days since the last commit. */
    readonly ageDays: number;
    readonly alive?: (pid: number) => boolean;
}
export type Answer = "remove" | "keep" | "stale";

/**
 * What becomes of one worktree or branch. It goes only when it is clean and its HEAD is contained in
 * a branch of the remote (nothing is lost), and either its work is finished (upstream gone, pull
 * request merged or closed) or it has no pull request and its last commit is older than the limit.
 */
export function verdict(
    facts: Facts,
    limit: number = LIMITS.maxDaysLocalBranchWithoutPullRequest,
): [Answer, string] {
    if (facts.current === true) return ["keep", "the session works here"];
    if (facts.prState === "OPEN") return ["keep", "its pull request is open"];
    const finished =
        facts.upstreamGone === true ||
        facts.prState === "MERGED" ||
        facts.prState === "CLOSED";
    const stale =
        facts.prState === undefined && !finished && facts.ageDays > limit;
    if (!finished && !stale) return ["keep", "its work is in progress"];
    if (facts.onRemote !== true) {
        if (stale)
            return [
                "stale",
                `no pull request for ${facts.ageDays} days and commits only here: push it and open one`,
            ];
        return ["keep", "its HEAD is in no branch of the remote"];
    }
    if (facts.clean === false)
        return ["keep", "it holds changes that are not committed"];
    const locked = facts.locked;
    if (
        locked !== undefined &&
        locked !== null &&
        locked !== "" &&
        !unlockable(locked, facts.alive ?? (() => true))
    )
        return ["keep", `locked: ${locked}`];
    return [
        "remove",
        finished ? "finished" : `no pull request for ${facts.ageDays} days`,
    ];
}

/** The output bases whose workspace is gone and whose Bazel server is not running. */
export function orphanedBases(
    bases: ReadonlyMap<string, readonly [string, number | undefined]>,
    exists: (path: string) => boolean,
    alive: (pid: number) => boolean,
): string[] {
    return [...bases]
        .filter(
            ([, [workspace, pid]]) =>
                workspace !== "" &&
                !exists(workspace) &&
                !(pid !== undefined && alive(pid)),
        )
        .map(([base]) => base)
        .toSorted();
}

/** A sentence when the sizes (name to bytes) together exceed the budget, else nothing. */
export function overBudget(
    sizes: Readonly<Record<string, number>>,
    budgetGb: number,
): string[] {
    const total = Object.values(sizes).reduce((a, b) => a + b, 0);
    if (total <= budgetGb * 1024 ** 3) return [];
    return [
        `worktrees and caches use ${(total / 1024 ** 3).toFixed(1)} GB, over the budget of ${budgetGb} GB: run mise run git:tidy, then remove the worktrees listed above that are finished`,
    ];
}

/** The settings of Bazel that bound the caches, read from `.bazelrc` text. */
export function cacheFaults(bazelrc: string): string[] {
    const lines = bazelrc
        .split("\n")
        .map((l) => l.trim())
        .filter((l) => !l.startsWith("#"));
    const has = (pattern: RegExp) => lines.some((l) => pattern.test(l));
    const faults: string[] = [];
    if (!has(/^build --disk_cache=~\/\.cache\//))
        faults.push("no disk cache under the home directory");
    if (!has(/^common --repository_cache=~\/\.cache\//))
        faults.push("no repository cache under the home directory");
    if (!has(/^build --experimental_disk_cache_gc_max_size=\d+[KMGT]$/))
        faults.push("the disk cache has no maximum size");
    if (!has(/^build --experimental_disk_cache_gc_max_age=\d+[dh]$/))
        faults.push("the disk cache has no maximum age");
    if (lines.some((l) => /(cache=)(\/home|\/Users)\//.test(l)))
        faults.push("a cache path names a user");
    return faults;
}

// What the commands gather, through the one port.
function git(runner: RunsACommand, where: string, ...args: string[]): string {
    const result = runner.run("git", ["-C", where, ...args]);
    if (result.status !== 0)
        throw new Error(`git ${args.join(" ")}: ${result.stderr.trim()}`);
    return result.stdout;
}

/** Checks out a linked worktree without the excluded folders, once; the main checkout and a worktree already decided stay as they are. */
export function sparse(
    runner: RunsACommand,
    where: string,
    excluded: readonly string[] = EXCLUDED,
): string {
    const own = git(runner, where, "rev-parse", "--absolute-git-dir").trim();
    const common = git(
        runner,
        where,
        "rev-parse",
        "--path-format=absolute",
        "--git-common-dir",
    ).trim();
    if (own === common) return "the main checkout is left whole";
    const config = (key: string) =>
        runner.run("git", ["-C", where, "config", "--get", key]).stdout.trim();
    if (config(MARKER) !== "") return "already decided for this worktree";
    if (config("core.sparseCheckout") === "true") return "already sparse";
    const tops = git(runner, where, "ls-tree", "-d", "--name-only", "HEAD")
        .split("\n")
        .filter((t) => t !== "");
    const folders = sparseDirectories(tops, excluded);
    const set = runner.run("git", [
        "-C",
        where,
        "sparse-checkout",
        "set",
        ...folders,
    ]);
    if (set.status !== 0) throw new Error(set.stderr.trim());
    git(runner, where, "config", "--worktree", MARKER, "applied");
    return `sparse checkout of ${folders.length} folders, without ${excluded.join(", ")}`;
}

/**
 * Adds a linked worktree born without the excluded folders: git adds it without a checkout (its index
 * is empty), the sparse patterns are written, then `git checkout` writes only what they include. No
 * file of an excluded folder is ever written, so the disk never holds them even for a moment; the
 * post-checkout hook stays only for a worktree added another way.
 */
export function addWorktree(
    runner: RunsACommand,
    root: string,
    path: string,
    branch: string,
    base: string,
    excluded: readonly string[] = EXCLUDED,
): string {
    const where = resolve(root, path);
    const exists =
        runner.run("git", [
            "-C",
            root,
            "rev-parse",
            "--verify",
            "--quiet",
            `refs/heads/${branch}`,
        ]).status === 0;
    git(
        runner,
        root,
        "worktree",
        "add",
        "--no-checkout",
        ...(exists ? [where, branch] : ["-b", branch, where, base]),
    );
    const said = sparse(runner, where, excluded);
    git(runner, where, "checkout");
    return `${where}: ${said}`;
}

/** The excluded folders that are on the disk of a worktree. */
export const writtenExcluded = (
    where: string,
    excluded: readonly string[] = EXCLUDED,
): string[] => excluded.filter((folder) => existsSync(join(where, folder)));

/** Includes `third_party/<name>` in this worktree. */
export function includeThirdParty(
    runner: RunsACommand,
    where: string,
    names: readonly string[],
): void {
    for (const name of names)
        if (!/^[A-Za-z0-9._-]+$/.test(name))
            throw new Error(
                `not the name of a folder of third_party/: ${name}`,
            );
    git(
        runner,
        where,
        "sparse-checkout",
        "add",
        ...names.map((n) => `third_party/${n}`),
    );
}

export interface Entry {
    readonly path: string;
    readonly branch: string | undefined;
    readonly locked: string | undefined;
}

/** `git worktree list --porcelain`; the first entry is the main one. */
export function parseWorktrees(porcelain: string): Entry[] {
    const found: { path: string; branch?: string; locked?: string }[] = [];
    for (const line of porcelain.split("\n")) {
        const space = line.indexOf(" ");
        const key = space < 0 ? line : line.slice(0, space);
        const value = space < 0 ? "" : line.slice(space + 1);
        const last = found.at(-1);
        if (key === "worktree") found.push({ path: value });
        else if (key === "branch" && last)
            last.branch = value.replace(/^refs\/heads\//, "");
        else if (key === "locked" && last)
            last.locked = value === "" ? "locked" : value;
    }
    return found.map((e) => ({
        path: e.path,
        branch: e.branch,
        locked: e.locked,
    }));
}

const RANK: Record<string, number> = { OPEN: 0, MERGED: 1, CLOSED: 2 };

/** branch to state, preferring OPEN over MERGED over CLOSED; empty when `gh` cannot be asked. */
export function pullRequests(
    runner: RunsACommand,
    root: string,
): Map<string, string> {
    const result = runner.run(
        "gh",
        [
            "pr",
            "list",
            "--state",
            "all",
            "--limit",
            "500",
            "--json",
            "headRefName,state",
        ],
        { cwd: root },
    );
    const states = new Map<string, string>();
    if (result.status !== 0) return states;
    const list = JSON.parse(result.stdout || "[]") as {
        headRefName: string;
        state: string;
    }[];
    for (const { headRefName, state } of list) {
        const known = states.get(headRefName);
        if (known === undefined || (RANK[state] ?? 9) < (RANK[known] ?? 9))
            states.set(headRefName, state);
    }
    return states;
}

export const pidAlive = (pid: number): boolean => {
    try {
        process.kill(pid, 0);
        return true;
    } catch (error) {
        return (error as NodeJS.ErrnoException).code !== "ESRCH";
    }
};

function factsOf(
    runner: RunsACommand,
    where: string,
    rev: string,
    branch: string | undefined,
    prs: ReadonlyMap<string, string>,
    gone: ReadonlySet<string>,
    today: Date,
): Facts {
    const sha = git(runner, where, "rev-parse", rev).trim();
    const day = git(runner, where, "log", "-1", "--format=%cs", rev).trim();
    return {
        prState: branch === undefined ? undefined : prs.get(branch),
        upstreamGone: branch !== undefined && gone.has(branch),
        onRemote:
            git(runner, where, "branch", "-r", "--contains", sha).trim() !== "",
        ageDays: Math.floor((today.getTime() - Date.parse(day)) / 86_400_000),
        alive: pidAlive,
    };
}

export function bazelUserRoot(): string {
    return (
        process.env["BAZEL_USER_ROOT"] ??
        join(
            homedir(),
            ".cache",
            "bazel",
            `_bazel_${process.env["USER"] ?? "user"}`,
        )
    );
}

export function readBases(
    userRoot: string,
): Map<string, readonly [string, number | undefined]> {
    const bases = new Map<string, readonly [string, number | undefined]>();
    if (!existsSync(userRoot)) return bases;
    for (const name of readdirSync(userRoot)) {
        const base = join(userRoot, name);
        const marker = join(base, "DO_NOT_BUILD_HERE");
        if (!existsSync(marker)) continue;
        const pidfile = join(base, "server", "server.pid.txt");
        const text = existsSync(pidfile)
            ? readFileSync(pidfile, "utf8").trim()
            : "";
        bases.set(base, [
            readFileSync(marker, "utf8").trim(),
            /^\d+$/.test(text) ? Number(text) : undefined,
        ]);
    }
    return bases;
}

export function removeOrphans(
    dryRun: boolean,
    userRoot = bazelUserRoot(),
): string[] {
    const lines: string[] = [];
    for (const base of orphanedBases(
        readBases(userRoot),
        existsSync,
        pidAlive,
    )) {
        lines.push(`remove: Bazel output base ${base}: its workspace is gone`);
        if (!dryRun) rmSync(base, { recursive: true, force: true });
    }
    return lines;
}

/** Removes what is finished, never by force; returns one line per decision. */
export function tidy(
    runner: RunsACommand,
    root: string,
    today: Date,
    dryRun: boolean,
    cwd: string = process.cwd(),
): string[] {
    const lines: string[] = [];
    runner.run("git", ["-C", root, "fetch", "--prune", "--quiet"]);
    const prs = pullRequests(runner, root);
    const refs = git(
        runner,
        root,
        "for-each-ref",
        "--format=%(refname:short) %(upstream:track)",
        "refs/heads",
    )
        .split("\n")
        .filter((r) => r !== "");
    const gone = new Set(
        refs
            .filter((r) => r.endsWith("[gone]"))
            .map((r) => r.split(" ")[0] ?? ""),
    );
    const entries = parseWorktrees(
        git(runner, root, "worktree", "list", "--porcelain"),
    );
    for (const entry of entries.slice(1)) {
        if (!existsSync(entry.path)) continue;
        const facts: Facts = {
            ...factsOf(
                runner,
                entry.path,
                "HEAD",
                entry.branch,
                prs,
                gone,
                today,
            ),
            current: cwd === entry.path || cwd.startsWith(`${entry.path}/`),
            clean:
                git(runner, entry.path, "status", "--porcelain").trim() === "",
            locked: entry.locked,
        };
        const [answer, reason] = verdict(facts);
        const label = `${entry.path} (${entry.branch ?? "detached"})`;
        lines.push(`${answer}: ${label}: ${reason}`);
        if (answer !== "remove" || dryRun) continue;
        if (existsSync(join(entry.path, "bazel-out")))
            runner.run("bazelisk", ["clean", "--expunge"], { cwd: entry.path });
        if (entry.locked !== undefined)
            runner.run("git", ["-C", root, "worktree", "unlock", entry.path]);
        const removed = runner.run("git", [
            "-C",
            root,
            "worktree",
            "remove",
            entry.path,
        ]);
        if (removed.status !== 0)
            lines.push(`keep: ${label}: git refused to remove it`);
        else if (entry.branch !== undefined)
            runner.run("git", ["-C", root, "branch", "-D", entry.branch]);
    }
    const held = new Set(entries.map((e) => e.branch));
    for (const ref of refs) {
        const name = ref.split(" ")[0] ?? "";
        if (held.has(name)) continue;
        const [answer, reason] = verdict({
            ...factsOf(runner, root, name, name, prs, gone, today),
            current: false,
            clean: true,
        });
        if (answer === "keep") continue;
        lines.push(`${answer}: branch ${name}: ${reason}`);
        if (answer === "remove" && !dryRun)
            runner.run("git", ["-C", root, "branch", "-D", name]);
    }
    if (!dryRun) git(runner, root, "worktree", "prune");
    return [...lines, ...removeOrphans(dryRun)];
}

export function sizeOf(runner: RunsACommand, path: string): number {
    if (!existsSync(path)) return 0;
    const out = runner.run("du", ["-sk", "--", path]).stdout.split(/\s+/)[0];
    return out === undefined || out === "" ? 0 : Number(out) * 1024;
}

export function diskSizes(
    runner: RunsACommand,
    root: string,
    caches: readonly string[],
): Record<string, number> {
    const sizes: Record<string, number> = {};
    for (const entry of parseWorktrees(
        git(runner, root, "worktree", "list", "--porcelain"),
    ).slice(1))
        if (existsSync(entry.path))
            sizes[entry.path] = sizeOf(runner, entry.path);
    for (const cache of caches) sizes[cache] = sizeOf(runner, cache);
    return sizes;
}

export const defaultCaches = (): string[] => [
    join(homedir(), ".cache", "bazel"),
    join(homedir(), ".cache", "bazel-repo"),
];

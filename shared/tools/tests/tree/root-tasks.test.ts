// The tasks of the root `mise.toml` that move, remove or publish things: each is run from its own
// text, in a temporary repository, with stand-ins for the outside tools.
//
// A task is read with the TOML loader, so the test runs what is written there and not a copy of it.
import { commandRunner } from "../../../core/src/process.ts";
import {
    existsSync,
    mkdirSync,
    readdirSync,
    readFileSync,
    rmSync,
    writeFileSync,
} from "node:fs";
import { basename, dirname, extname, join, relative, resolve } from "node:path";
import { afterEach, beforeEach, describe, expect, test } from "vitest";

import {
    FileError,
    parseJsonText,
    parseTomlText,
    parseYamlText,
} from "../../../core/src/index.ts";
import { fitness } from "../../../core/src/testing.ts";
import { scratch } from "../helpers/scratch-repo.ts";
import { StandIns } from "../helpers/standins.ts";
import type { Run } from "../helpers/standins.ts";

const SHARED = resolve(import.meta.dirname, "..", "..", "..");
const MONOREPO = resolve(SHARED, "..");

interface Task {
    readonly run?: string | readonly string[];
    readonly depends?: readonly string[];
}
type Tasks = Record<string, Task>;

function tasksOf(file: string): Tasks {
    const parsed = parseTomlText(file, readFileSync(file, "utf8"));
    const tasks = (parsed as Record<string, unknown>)["tasks"];
    if (tasks === null || typeof tasks !== "object" || Array.isArray(tasks))
        throw new FileError(file, "tasks", "must be a table");
    return tasks as Tasks;
}

const TASKS = tasksOf(join(MONOREPO, "mise.toml"));

function commandsIn(tasks: Tasks, name: string): string[] {
    const run = tasks[name]?.run;
    if (run === undefined)
        throw new FileError("mise.toml", `tasks.${name}`, "has no run");
    return typeof run === "string" ? [run] : [...run];
}

const commandsOf = (name: string): string[] => commandsIn(TASKS, name);

/** Every command of the task in turn, stopping at the first that fails, as mise does. */
function runCommands(
    stand: StandIns,
    commands: readonly string[],
    cwd: string,
    env: Record<string, string> = {},
): Run {
    let result: Run = { status: 0, stdout: "", stderr: "" };
    for (const command of commands) {
        result = stand.run(["bash", "-c", "-o", "errexit", command], {
            cwd,
            env,
        });
        if (result.status !== 0) break;
    }
    return result;
}

const runTask = (
    stand: StandIns,
    name: string,
    cwd: string,
    env: Record<string, string> = {},
): Run => runCommands(stand, commandsOf(name), cwd, env);

/** Runs git in `directory` with an identity and without signing; returns its standard output. */
function git(directory: string, ...args: string[]): string {
    const all = [
        "-C",
        directory,
        "-c",
        "user.name=t",
        "-c",
        "user.email=t@e.test",
        "-c",
        "commit.gpgsign=false",
        "-c",
        "protocol.file.allow=always",
        ...args,
    ];
    const result = commandRunner.run("git", all, {
        stdio: ["ignore", "pipe", "pipe"],
    });
    if (result.status !== 0)
        throw new Error(`git ${all.join(" ")} failed: ${result.stderr}`);
    return result.stdout;
}

let tmp = "";
let stand: StandIns;
let repo = "";

beforeEach(() => {
    tmp = scratch();
    stand = new StandIns(join(tmp, "stand"));
    repo = join(tmp, "repo");
    mkdirSync(repo);
    git(repo, "init", "-q", "-b", "main");
});
afterEach(() => {
    rmSync(tmp, { recursive: true, force: true });
});

function put(root: string, name: string, text = "x"): void {
    mkdirSync(dirname(join(root, name)), { recursive: true });
    writeFileSync(join(root, name), text);
}

// ---- clean ------------------------------------------------------------------------------------

/** The paths a clean by `commands` removes that it must keep, or keeps that it must remove. */
function cleanFaults(commands: readonly string[]): string[] {
    stand.add("bazelisk");
    const removed = ["a/.cache/x", "a/b/.cache/y", ".cache/x"];
    const kept = [
        "third_party/p/.cache/x",
        ".worktrees/w/.cache/x",
        "node_modules/m/.cache/x",
        "a/node_modules/m/.cache/x",
        "plain/file.txt",
    ];
    for (const name of [...removed, ...kept]) put(repo, name);
    // A tracked file that merely has the name of a cache is not a directory: it stays.
    put(repo, "docs/.cache", "tracked");
    git(repo, "add", "docs/.cache", "plain/file.txt");
    const result = runCommands(stand, commands, repo);
    expect(result.status, result.stderr).toBe(0);
    expect(stand.calls("bazelisk")).toEqual(["clean"]);
    return [
        ...removed.filter((name) => existsSync(join(repo, name))),
        ...[...kept, "docs/.cache"].filter(
            (name) => !existsSync(join(repo, name)),
        ),
    ];
}

describe("clean", () => {
    test("test_clean_removes_only_the_caches", () => {
        expect(cleanFaults(commandsOf("clean"))).toEqual([]);
    });

    test("test_clean_removes_only_the_caches_detects_violation", () => {
        const careless = commandsOf("clean").map((c) =>
            c.replace(" ':(exclude,glob)third_party/**'", ""),
        );
        expect(careless).not.toEqual(commandsOf("clean"));
        expect(cleanFaults(careless)).toEqual(["third_party/p/.cache/x"]);
    });

    test("test_clean_removes_only_the_caches_tracked_file_inside", () => {
        stand.add("bazelisk");
        put(repo, ".cache/tracked.txt");
        git(repo, "add", "-f", ".cache/tracked.txt");
        runTask(stand, "clean", repo);
        expect(existsSync(join(repo, ".cache", "tracked.txt"))).toBe(true);
    });
});

// ---- git hooks --------------------------------------------------------------------------------

interface Job {
    readonly name?: string;
    readonly run?: string;
}
type Hooks = Record<string, { readonly jobs?: readonly Job[] }>;

const HOOKS = [
    "pre-commit",
    "commit-msg",
    "pre-push",
    "post-merge",
    "post-checkout",
];

/** The `mise run <task>` calls of the jobs of a lefthook file that name no task of the root, and the hooks it does not define. */
function hookFaults(text: string, tasks: Tasks): string[] {
    const hooks = parseYamlText("lefthook.yml", text) as Hooks;
    const faults: string[] = [];
    for (const hook of HOOKS) {
        const jobs = hooks[hook]?.jobs ?? [];
        if (jobs.length === 0) faults.push(`${hook}: no job`);
        for (const job of jobs) {
            const task = /mise run (\S+)/.exec(job.run ?? "")?.[1];
            if (task !== undefined && !(task in tasks))
                faults.push(`${hook}: ${job.name ?? "?"} runs no task ${task}`);
        }
    }
    return faults;
}

const LEFTHOOK = readFileSync(join(MONOREPO, "lefthook.yml"), "utf8");
const SHARED_LEFTHOOK = readFileSync(join(SHARED, "lefthook.yml"), "utf8");
// The lefthook pinned in shared/mise.toml, found from there: the root, where the checks also run these tests, does not pin it.
const LEFTHOOK_BIN = commandRunner
    .run("mise", ["which", "lefthook"], { cwd: SHARED })
    .stdout.trim();

/** The `run` text of the job `name` of the hook `hook` of a lefthook file. */
function jobRun(text: string, hook: string, name: string): string {
    const hooks = parseYamlText("lefthook.yml", text) as Hooks;
    const run = hooks[hook]?.jobs?.find((job) => job.name === name)?.run;
    if (run === undefined)
        throw new FileError("lefthook.yml", `${hook}.${name}`, "has no run");
    return run;
}

describe("hooks", () => {
    test("test_every_installed_hook_names_a_task_that_exists_four_hooks", () => {
        expect(
            hookFaults(LEFTHOOK, TASKS).filter((f) => f.endsWith("no job")),
        ).toEqual([]);
    });

    test("test_every_installed_hook_names_a_task_that_exists_four_hooks_detects_violation", () => {
        expect(hookFaults("pre-commit:\n  jobs: []\n", TASKS)).toContain(
            "commit-msg: no job",
        );
    });

    test("test_every_installed_hook_names_a_task_that_exists", () => {
        expect(hookFaults(LEFTHOOK, TASKS)).toEqual([]);
    });

    test("test_every_installed_hook_names_a_task_that_exists_detects_violation", () => {
        expect(
            hookFaults(
                LEFTHOOK.replace("mise run pre-push", "mise run nope"),
                TASKS,
            ),
        ).toEqual(["pre-push: fast-rule-checks runs no task nope"]);
    });
});

// ---- post-merge: remove what was merged -------------------------------------------------------

function cloneOfRemote(): { remote: string; clone: string } {
    const remote = join(tmp, "remote.git");
    git(tmp, "init", "-q", "--bare", "-b", "main", remote);
    const clone = join(tmp, "clone");
    git(tmp, "clone", "-q", remote, clone);
    put(clone, "f");
    git(clone, "add", "f");
    git(clone, "commit", "-qm", "first");
    git(clone, "push", "-q", "-u", "origin", "main");
    return { remote, clone };
}

const branchesOf = (clone: string): string[] =>
    git(clone, "branch", "--format=%(refname:short)")
        .split(/\s+/)
        .filter(Boolean)
        .toSorted();

const TIDY_JOB = jobRun(LEFTHOOK, "post-merge", "remove-what-was-merged");
const TIDY = commandsOf("git:tidy");

function tidySurvivors(
    commands: readonly string[],
): [number | null, string[], boolean] {
    const { remote, clone } = cloneOfRemote();
    for (const branch of ["merged", "alive"]) {
        git(clone, "branch", branch);
        git(clone, "push", "-q", "-u", "origin", branch);
    }
    git(clone, "branch", "local-only");
    const worktree = join(tmp, "wt-merged");
    git(clone, "worktree", "add", "-q", worktree, "merged");
    git(remote, "branch", "-D", "merged");
    const result = runCommands(stand, commands, clone);
    return [result.status, branchesOf(clone), existsSync(worktree)];
}

describe("post-merge", () => {
    test("test_tidy_removes_only_branches_whose_remote_is_gone", () => {
        expect(TIDY_JOB).toBe("mise run git:tidy");
        expect(tidySurvivors(TIDY)).toEqual([
            0,
            ["alive", "local-only", "main"],
            false,
        ]);
    });

    test("test_tidy_removes_only_branches_whose_remote_is_gone_detects_violation", () => {
        const everything = TIDY.map((c) =>
            c.replace(
                'worktrees-tool.ts" tidy',
                'worktrees-tool.ts" tidy --dry-run',
            ),
        );
        expect(everything).not.toEqual(TIDY);
        expect(tidySurvivors(everything)).not.toEqual([
            0,
            ["alive", "local-only", "main"],
            false,
        ]);
    });

    test("test_tidy_removes_only_branches_whose_remote_is_gone_checked_out_branch", () => {
        const { remote, clone } = cloneOfRemote();
        git(clone, "checkout", "-q", "-b", "current");
        git(clone, "push", "-q", "-u", "origin", "current");
        git(remote, "branch", "-D", "current");
        runCommands(stand, TIDY, clone);
        expect(branchesOf(clone)).toContain("current");
    });
});

// ---- pre-commit: each formatter gets only its files -------------------------------------------

/** Runs the pre-commit hook of `text` with lefthook in the scratch repository, the formatters being stand-ins. */
function preCommit(text = LEFTHOOK, prettier = ""): Run {
    stand.add("prettier", prettier);
    for (const tool of ["taplo", "typos", "mise"]) stand.add(tool);
    writeFileSync(join(repo, "lefthook.yml"), text);
    put(repo, "shared/lefthook.yml", SHARED_LEFTHOOK);
    return stand.run([LEFTHOOK_BIN, "run", "pre-commit"], { cwd: repo });
}

function stage(files: Record<string, string>): void {
    for (const [name, text] of Object.entries(files)) put(repo, name, text);
    git(repo, "add", "-A");
}

const STAGED = { "a.toml": "a = 1\n", "b.py": "x = 1\n", "c.md": "# c\n" };

describe("pre-commit", () => {
    test("test_the_pre_commit_hook_gives_each_formatter_only_its_files_empty_index", () => {
        const result = preCommit();
        expect(result.status, result.stderr).toBe(0);
        for (const tool of ["prettier", "taplo", "typos"])
            expect(stand.calls(tool)).toEqual([]);
    });

    test("test_the_pre_commit_hook_gives_each_formatter_only_its_files", () => {
        stage(STAGED);
        const result = preCommit();
        expect(result.status, result.stdout).toBe(0);
        expect(stand.calls("taplo")).toEqual(["fmt --check a.toml"]);
        expect(stand.calls("prettier")).toEqual([
            "--check --ignore-unknown a.toml b.py c.md",
        ]);
    });

    test("test_the_pre_commit_hook_gives_each_formatter_only_its_files_detects_violation", () => {
        stage(STAGED);
        const unfiltered = LEFTHOOK.replace(/\n\s+glob: "\*\.toml"/, "");
        expect(unfiltered).not.toEqual(LEFTHOOK);
        preCommit(unfiltered);
        expect(stand.calls("taplo")).not.toEqual(["fmt --check a.toml"]);
    });

    test("test_the_pre_commit_hook_gives_each_formatter_only_its_files_deleted_file", () => {
        stage({ "gone.py": "x = 1\n", "kept.md": "# k\n" });
        git(repo, "commit", "-qm", "first");
        rmSync(join(repo, "gone.py"));
        stage({ "kept.md": "# kept\n" });
        preCommit();
        expect(stand.calls("prettier").join(" ")).not.toContain("gone.py");
    });

    test("test_the_pre_commit_hook_gives_each_formatter_only_its_files_formatter_fails", () => {
        stage({ "b.md": "# b\n" });
        expect(preCommit(LEFTHOOK, "exit 1").status).not.toBe(0);
    });
});

describe("pre-commit is light", () => {
    const preCommitRuns = (text: string): string[] =>
        (
            (parseYamlText("lefthook.yml", text) as Hooks)["pre-commit"]
                ?.jobs ?? []
        ).map((job) => job.run ?? "");
    const wholeCheck = (commands: readonly string[]) =>
        commands.some((command) => /mise run [\w:/]*check\b/.test(command));

    test("test_the_pre_commit_hook_runs_only_the_tests_related_to_the_staged_files", () => {
        expect(wholeCheck(preCommitRuns(LEFTHOOK))).toBe(false);
        stand.add("oxlint");
        stand.add("npx");
        stage({ "shared/tools/src/x.ts": "export const x = 1;\n" });
        const result = preCommit();
        expect(result.status, result.stderr).toBe(0);
        expect(stand.calls("oxlint")).toEqual(["shared/tools/src/x.ts"]);
        expect(stand.calls("npx")).toEqual([
            "--no-install vitest related --run ./src/x.ts",
        ]);
    });

    test("test_the_pre_commit_hook_runs_only_the_tests_related_to_the_staged_files_detects_violation", () => {
        const heavy = `${LEFTHOOK}\n`.replace(
            "pre-commit:\n  jobs:\n",
            "pre-commit:\n  jobs:\n    - name: whole\n      run: mise run typed:check\n",
        );
        expect(heavy).not.toEqual(`${LEFTHOOK}\n`);
        expect(wholeCheck(preCommitRuns(heavy))).toBe(true);
    });
});

// ---- setup, update ----------------------------------------------------------------------------

const SETUP_CALLS: Record<string, string[]> = {
    mise: ["install", "run //shared:setup"],
    bazelisk: ["fetch //..."],
};

function setupCalls(commands: readonly string[]): Record<string, string[]> {
    for (const tool of Object.keys(SETUP_CALLS)) stand.add(tool);
    // Both tools are the stand-ins: the commands are run as the task lists them, in order.
    for (const command of commands)
        expect(stand.run(["bash", "-c", command], { cwd: tmp }).status).toBe(0);
    return Object.fromEntries(
        Object.keys(SETUP_CALLS).map((tool) => [tool, stand.calls(tool)]),
    );
}

const UPDATE_CALLS: Record<string, string[]> = {
    bazelisk: ["mod deps --lockfile_mode=update"],
    pnpm: ["import"],
    mise: ["lock", "run generate"],
};

/** Why `commands` do not refresh the locks and then regenerate, or [] when they do. */
function updateFaults(on: StandIns, commands: readonly string[]): string[] {
    for (const tool of [...Object.keys(UPDATE_CALLS), "npm"]) on.add(tool);
    const faults: string[] = [];
    if (commands.at(-1) !== "mise run generate")
        faults.push("the generated files come last");
    for (const command of commands)
        expect(on.run(["bash", "-c", command], { cwd: tmp }).status).toBe(0);
    for (const [tool, calls] of Object.entries(UPDATE_CALLS)) {
        if (JSON.stringify(on.calls(tool)) !== JSON.stringify(calls))
            faults.push(`${tool}: ${JSON.stringify(on.calls(tool))}`);
    }
    const steps = commands.map((c) => c.split(/\s+/)[0] ?? "");
    if (steps.indexOf("pnpm") < steps.indexOf("npm"))
        faults.push("the pnpm lock is imported before the npm lock it follows");
    return faults;
}

describe("setup and update", () => {
    test("test_setup_runs_its_steps_in_order", () => {
        expect(setupCalls(commandsOf("setup"))).toEqual(SETUP_CALLS);
    });

    test("test_setup_runs_its_steps_in_order_detects_violation", () => {
        expect(setupCalls(commandsOf("setup").toReversed())).not.toEqual(
            SETUP_CALLS,
        );
    });

    test("test_update_regenerates_the_files_after_the_locks", () => {
        expect(updateFaults(stand, commandsOf("update"))).toEqual([]);
    });

    test("test_update_regenerates_the_files_after_the_locks_detects_violation", () => {
        const commands = commandsOf("update");
        const generateFirst = [commands.at(-1) ?? "", ...commands.slice(0, -1)];
        expect(updateFaults(stand, generateFirst)).toContain(
            "the generated files come last",
        );
        const pnpmFirst = [
            ...commands.filter((c) => c.startsWith("pnpm")),
            ...commands.filter((c) => !c.startsWith("pnpm")),
        ];
        expect(
            updateFaults(new StandIns(join(tmp, "other")), pnpmFirst),
        ).toContain("the pnpm lock is imported before the npm lock it follows");
    });
});

// ---- release:prepare, deploy, run: the components they name -----------------------------------

function components(): {
    folders: string[];
    manifest: Record<string, unknown>;
} {
    const configFile = join(MONOREPO, "release-please-config.json");
    const manifestFile = join(MONOREPO, ".release-please-manifest.json");
    const config = parseJsonText(
        configFile,
        readFileSync(configFile, "utf8"),
    ) as { packages?: Record<string, unknown> };
    const manifest = parseJsonText(
        manifestFile,
        readFileSync(manifestFile, "utf8"),
    ) as Record<string, unknown>;
    return { folders: Object.keys(config.packages ?? {}), manifest };
}

function componentFaults(
    root: string,
    folders: readonly string[],
    manifest: Record<string, unknown>,
): string[] {
    const faults: string[] = [];
    if (
        JSON.stringify(folders.toSorted()) !==
        JSON.stringify(Object.keys(manifest).toSorted())
    )
        faults.push("config and manifest name different folders");
    for (const folder of folders) {
        const build = join(root, folder, "BUILD.bazel");
        if (
            !existsSync(build) ||
            !readFileSync(build, "utf8").includes("component(")
        )
            faults.push(`${folder} has no //${folder}:component to promote`);
    }
    return faults;
}

function releaseCall(commands: readonly string[]): string {
    stand.add("release-please");
    const result = runCommands(stand, commands, tmp, {
        usage_component: "services/status",
        GH_TOKEN: "t",
    });
    expect(result.status, result.stderr).toBe(0);
    const [call, ...others] = stand.calls("release-please");
    expect(others).toEqual([]);
    return call ?? "";
}

const releaseFaults = (call: string): string[] =>
    [
        "--target-branch=green/services/status",
        "--config-file=release-please-config.json",
        "--manifest-file=.release-please-manifest.json",
    ].filter((flag) => !call.includes(flag));

// A component that is deployed by another workflow, named with the reason.
const NOT_DEPLOYED_BY_ITS_OWN_WORKFLOW: Record<string, string> = {
    www: "site.yml",
    releases: "publish.yml",
};
const WORKFLOWS = join(MONOREPO, ".github", "workflows");

function notWorkspaces(root: string, workspaces: readonly string[]): string[] {
    return workspaces.filter(
        (folder) => !existsSync(join(root, folder, "package.json")),
    );
}

function runCall(commands: readonly string[]): string[] {
    stand.add("npm");
    const result = runCommands(stand, commands, tmp, { usage_folder: "www" });
    expect(result.status).toBe(0);
    return stand.calls("npm");
}

describe("the components the release, deploy and run tasks name", () => {
    test("test_every_component_has_a_manifest_entry_and_a_build_target", () => {
        const { folders, manifest } = components();
        expect(folders.length).toBeGreaterThan(0);
        expect(componentFaults(MONOREPO, folders, manifest)).toEqual([]);
    });

    test("test_every_component_has_a_manifest_entry_and_a_build_target_detects_violation", () => {
        put(tmp, "a/BUILD.bazel", 'component(name = "a")\n');
        put(tmp, "b/BUILD.bazel", "# no target\n");
        expect(
            componentFaults(tmp, ["a", "b", "c"], { a: "1", b: "1" }),
        ).toEqual([
            "config and manifest name different folders",
            "b has no //b:component to promote",
            "c has no //c:component to promote",
        ]);
    });

    test("test_a_release_pull_request_is_made_from_the_green_ref_of_the_component", () => {
        expect(
            releaseFaults(releaseCall(commandsOf("release:prepare"))),
        ).toEqual([]);
    });

    test("test_a_release_pull_request_is_made_from_the_green_ref_of_the_component_detects_violation", () => {
        const fromMain = commandsOf("release:prepare").map((c) =>
            c.replace('"green/${usage_component}"', "main"),
        );
        expect(fromMain).not.toEqual(commandsOf("release:prepare"));
        expect(releaseFaults(releaseCall(fromMain))).toEqual([
            "--target-branch=green/services/status",
        ]);
    });

    test("test_every_component_has_the_deploy_workflow_the_deploy_task_starts", () => {
        for (const folder of components().folders) {
            const elsewhere = NOT_DEPLOYED_BY_ITS_OWN_WORKFLOW[folder];
            const name = elsewhere ?? `deploy-${basename(folder)}.yml`;
            expect(existsSync(join(WORKFLOWS, name)), name).toBe(true);
        }
    });

    test("test_every_component_has_the_deploy_workflow_the_deploy_task_starts_detects_violation", () => {
        const undeclared = components().folders.filter(
            (f) => !existsSync(join(WORKFLOWS, `deploy-${basename(f)}.yml`)),
        );
        expect(
            undeclared.toSorted(),
            "a component without a deploy workflow must be declared with the workflow that deploys it",
        ).toEqual(Object.keys(NOT_DEPLOYED_BY_ITS_OWN_WORKFLOW).toSorted());
    });

    test("test_every_component_has_the_deploy_workflow_the_deploy_task_starts_named_by_the_folder", () => {
        stand.add("gh");
        const result = runTask(stand, "deploy", tmp, {
            usage_component: "services/status",
        });
        expect(result.status, result.stderr).toBe(0);
        expect(stand.calls("gh")).toEqual(["workflow run deploy-status.yml"]);
    });

    test("test_the_run_task_serves_only_a_workspace_of_the_monorepo", () => {
        const file = join(MONOREPO, "package.json");
        const workspaces = (
            parseJsonText(file, readFileSync(file, "utf8")) as {
                workspaces: string[];
            }
        ).workspaces;
        expect(workspaces).toContain("www");
        expect(runCall(commandsOf("run"))).toEqual(["run dev --workspace www"]);
        expect(notWorkspaces(MONOREPO, workspaces)).toEqual([]);
    });

    test("test_the_run_task_serves_only_a_workspace_of_the_monorepo_detects_violation", () => {
        put(tmp, "site/package.json", "{}");
        expect(notWorkspaces(tmp, ["site", "gone"])).toEqual(["gone"]);
        const unscoped = commandsOf("run").map((c) =>
            c.replace(' --workspace "${usage_folder}"', ""),
        );
        expect(unscoped).not.toEqual(commandsOf("run"));
        expect(runCall(unscoped)).not.toEqual(["run dev --workspace www"]);
    });
});

// ---- links:check, vulnerabilities:scan --------------------------------------------------------

function bash(command: string, cwd: string): number | null {
    return commandRunner.run("bash", ["-c", command], { cwd }).status;
}

function linkCheckFindsDeadLink(command: string): boolean {
    put(tmp, "ok.md", "[a](other.md)\n");
    put(tmp, "other.md", "x\n");
    expect(bash(command, tmp)).toBe(0);
    put(tmp, "ok.md", "[a](missing.md)\n");
    return bash(command, tmp) !== 0;
}

function scanFaults(commands: readonly string[]): string[] {
    stand.add("trivy");
    runCommands(stand, commands, tmp);
    const [call = ""] = stand.calls("trivy");
    return [
        "--exit-code 1",
        "--scanners vuln",
        "--skip-dirs third_party",
    ].filter((flag) => !call.includes(flag));
}

describe("links:check and vulnerabilities:scan", () => {
    test("test_the_link_check_finds_a_dead_relative_link", () => {
        expect(linkCheckFindsDeadLink(commandsOf("links:check")[0] ?? "")).toBe(
            true,
        );
    });

    test("test_the_link_check_finds_a_dead_relative_link_detects_violation", () => {
        const command = commandsOf("links:check")[0] ?? "";
        const blind = command.replace("'**/*.md'", "'**/*.nothing'");
        expect(blind).not.toBe(command);
        expect(linkCheckFindsDeadLink(blind)).toBe(false);
    });

    test("test_the_vulnerability_scan_fails_on_a_finding", () => {
        expect(scanFaults(commandsOf("vulnerabilities:scan"))).toEqual([]);
    });

    test("test_the_vulnerability_scan_fails_on_a_finding_detects_violation", () => {
        const reportsOnly = commandsOf("vulnerabilities:scan").map((c) =>
            c.replace("--exit-code 1", "--exit-code 0"),
        );
        expect(reportsOnly).not.toEqual(commandsOf("vulnerabilities:scan"));
        expect(scanFaults(reportsOnly)).toEqual(["--exit-code 1"]);
    });
});

// ---- adr:check --------------------------------------------------------------------------------

const ADRS_TOML = readFileSync(
    join(MONOREPO, "infrastructure", "adrs.toml"),
    "utf8",
);
const GOOD_ADR = `---
number: 1
title: A decision
status: accepted
date: 2026-12-01
decision-makers:
  - founder
---

# A decision

## Context and Problem Statement

A problem.

## Considered Options

- One

## Decision Outcome

Chosen option: "One", because it is the only one.
`;

function adrFolder(name: string, text: string): void {
    put(tmp, `${name}/adrs.toml`, ADRS_TOML);
    put(tmp, `${name}/docs/adr/0001-a-decision.md`, text);
}

function adrCheck(commands: readonly string[]): Run {
    adrFolder("good", GOOD_ADR);
    adrFolder("bad", "garbage\n");
    mkdirSync(join(tmp, "none"));
    return runCommands(stand, commands, tmp, { FOLDERS: "good bad none" });
}

describe("adr:check", () => {
    test("test_every_adr_of_a_folder_is_well_formed", () => {
        const result = adrCheck(commandsOf("adr:check"));
        expect(
            result.status,
            "a malformed record in one folder fails the task for all",
        ).not.toBe(0);
        expect(result.stderr + result.stdout).toContain("bad");
    });

    test("test_every_adr_of_a_folder_is_well_formed_detects_violation", () => {
        const forgiving = commandsOf("adr:check").map((c) =>
            c.replace("|| status=1", "|| true"),
        );
        expect(forgiving).not.toEqual(commandsOf("adr:check"));
        expect(
            adrCheck(forgiving).status,
            "a task that forgets a failed folder passes a malformed record",
        ).toBe(0);
    });

    test("test_every_adr_of_a_folder_is_well_formed_passes_when_well_formed", () => {
        adrFolder("good", GOOD_ADR);
        mkdirSync(join(tmp, "none"));
        const result = runTask(stand, "adr:check", tmp, {
            FOLDERS: "good none",
        });
        expect(result.status, result.stdout + result.stderr).toBe(0);
    });

    test("test_every_adr_of_a_folder_is_well_formed_runs_in_the_root_check", () => {
        expect(TASKS["root:check"]?.depends).toContain("adr:check");
    });
});

// ---- the tasks the workflows run --------------------------------------------------------------

function* filesBelow(directory: string): Generator<string> {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        const path = join(directory, entry.name);
        if (entry.isDirectory()) yield* filesBelow(path);
        else if (entry.isFile()) yield path;
    }
}

/** The tasks of one folder, as `//<folder>:<task>` addresses them: its `mise.toml` and the files of its `mise-tasks/`, `_default` naming the group itself. */
function folderTasks(folder: string, root: string = MONOREPO): Set<string> {
    const base = folder === "" ? root : join(root, folder);
    const names = new Set<string>();
    const config = join(base, "mise.toml");
    if (existsSync(config))
        for (const name of Object.keys(tasksOf(config))) names.add(name);
    const tasks = join(base, "mise-tasks");
    if (existsSync(tasks)) {
        for (const path of filesBelow(tasks)) {
            if (extname(path) !== "") continue;
            const inner = relative(tasks, path).split("/");
            if (inner.at(-1) === "_default") inner.pop();
            names.add(inner.join(":"));
        }
    }
    return names;
}

/** A name with `//<folder>:` is looked up in that folder; a bare name in any folder the file runs commands in (its `working-directory:` values) or at the root. */
function taskExists(
    name: string,
    folders: ReadonlySet<string>,
    root: string = MONOREPO,
): boolean {
    if (name.startsWith("//")) {
        const rest = name.slice(2);
        const colon = rest.indexOf(":");
        return folderTasks(rest.slice(0, colon), root).has(
            rest.slice(colon + 1),
        );
    }
    return [...folders, ""].some((folder) =>
        folderTasks(folder, root).has(name),
    );
}

function workflowTaskFaults(
    text: string,
    root: string = MONOREPO,
    where = "workflow",
): string[] {
    const folders = new Set(
        [...text.matchAll(/working-directory:\s*['"]?([\w./-]+)/g)].map(
            (m) => m[1] ?? "",
        ),
    );
    const faults: string[] = [];
    for (const match of text.matchAll(/mise run ([^\s"'`|;&)]+)/g)) {
        const name = match[1] ?? "";
        if (!name.includes("$") && !taskExists(name, folders, root))
            faults.push(
                `${where}: \`mise run ${name}\` names no task; write \`//<folder>:${name}\` or fix the name`,
            );
    }
    for (const part of text
        .split(/\n\s*uses: \.\/\.github\/workflows\/check\.yml/)
        .slice(1)) {
        const block = part.split(/\n {2}\S/)[0] ?? "";
        const folder = /\n\s+folder:\s*['"]?([^\s'"]+)/.exec(block)?.[1];
        const task = /\n\s+task:\s*['"]?([^\s'"]+)/.exec(block)?.[1];
        if (folder === undefined || folder.includes("${{")) continue;
        const name = task ?? "check";
        if (name.includes("${{")) continue;
        const address = name.startsWith("//") ? name : `//${folder}:${name}`;
        if (!taskExists(address, new Set(), root))
            faults.push(
                `${where}: check.yml is asked for \`${address}\`, which is no task`,
            );
    }
    return faults;
}

describe("the tasks the workflows run", () => {
    test("test_every_task_a_workflow_runs_exists", () => {
        const faults: string[] = [];
        const workflows = join(MONOREPO, ".github");
        for (const path of [...filesBelow(workflows)]
            .filter((p) => p.endsWith(".yml"))
            .toSorted())
            faults.push(
                ...workflowTaskFaults(
                    readFileSync(path, "utf8"),
                    MONOREPO,
                    relative(MONOREPO, path),
                ),
            );
        expect(faults.join("\n")).toBe("");
    });

    test("test_every_task_a_workflow_runs_exists_detects_violation", () => {
        put(tmp, "shared/mise-tasks/components/promote", "");
        put(tmp, "mise.toml", '[tasks.check]\nrun = "true"\n');
        const good =
            "run: mise run //shared:components:promote x\nrun: mise run check\n";
        expect(workflowTaskFaults(good, tmp)).toEqual([]);
        expect(
            workflowTaskFaults('run: mise run components:promote "$C"\n', tmp),
        ).not.toEqual([]);
        const caller =
            "jobs:\n  a:\n    uses: ./.github/workflows/check.yml\n" +
            "    with:\n      folder: shared\n      task: components:show\n";
        expect(workflowTaskFaults(caller, tmp)).not.toEqual([]);
        expect(
            workflowTaskFaults(caller.replace("show", "promote"), tmp),
        ).toEqual([]);
    });
});

// ---- typedCodeAndCueAreCheckedAtTheCommitMoment -----------------------------------------------

const TYPED_PARTS = [
    "oxlint --deny-warnings",
    "cue fmt --check",
    "cue vet",
    "bin/vet.ts",
];

/** What the commit moment of the monorepo does not run of the typed code and of CUE. */
function typedCheckFaults(tasks: Tasks): string[] {
    const faults: string[] = [];
    if (!(tasks["root:check"]?.depends ?? []).includes("typed:check"))
        faults.push("root:check does not depend on typed:check");
    // The tests run in a task of their own, which CI splits into parallel jobs; the full check runs both.
    if (!(tasks["check"]?.depends ?? []).includes("typed:test"))
        faults.push("check does not depend on typed:test");
    if (!commandsIn(tasks, "typed:test").join(" ").includes("npm test"))
        faults.push("typed:test does not run npm test");
    const commands = commandsIn(tasks, "typed:check").join(" ");
    // The type check is the `<name>_typecheck_test` of each ts_project (shared/bazel/typescript.bzl), which the
    // Bazel tests of the commit moment run: `test` locally, `affected:test` in CI.
    for (const task of ["test", "affected:test"])
        if (!commandsIn(tasks, task).join(" ").includes("bazelisk test"))
            faults.push(`${task} does not run the type check (bazelisk test)`);
    return [
        ...faults,
        ...TYPED_PARTS.filter((part) => !commands.includes(part)).map(
            (part) => `typed:check does not run ${part}`,
        ),
    ];
}

fitness("typedCodeAndCueAreCheckedAtTheCommitMoment", {
    check: typedCheckFaults,
    conforming: TASKS,
    violating: {
        input: {
            ...TASKS,
            "typed:check": {
                run: commandsOf("typed:check").filter(
                    (c) => !c.includes("cue vet"),
                ),
            },
        },
        violations: ["typed:check does not run cue vet"],
    },
});

test("the commit moment of the monorepo depends on the typed check", () => {
    expect(
        typedCheckFaults({ ...TASKS, "root:check": { depends: [] } }),
    ).toEqual(["root:check does not depend on typed:check"]);
});

test("the type check of the commit moment is the Bazel test of each ts_project", () => {
    expect(
        typedCheckFaults({ ...TASKS, test: { run: "bazelisk build //..." } }),
    ).toEqual(["test does not run the type check (bazelisk test)"]);
});

// ---- theFastRuleChecksRunBeforeAPushAndInCi -------------------------------------------------------

/** The rules the requirement names, each as the end of the task that checks it. */
const FAST_RULES = [
    "requirements:language",
    "naming:check",
    "work:check",
    "generate:check",
];

interface PushInput {
    readonly lefthook: string;
    readonly root: Tasks;
    /** The tasks of each folder, by folder, for a dependency written `//<folder>:<task>`. */
    readonly folders: Readonly<Record<string, Tasks>>;
}

/** Whether CI runs `task`: a root task through root:check, a task of a folder through its check or static:check. */
function ranInCi(task: string, input: PushInput): boolean {
    const scoped = /^\/\/([^:]+):(.+)$/.exec(task);
    if (scoped === null)
        return (input.root["root:check"]?.depends ?? []).includes(task);
    const tasks = input.folders[scoped[1] ?? ""] ?? {};
    const name = scoped[2] ?? "";
    return ["check", "static:check"].some((entry) =>
        (tasks[entry]?.depends ?? []).includes(name),
    );
}

/** A rule the pre-push hook does not check, and a check of the hook that CI does not run. */
function prePushFaults(input: PushInput): string[] {
    const faults: string[] = [];
    const hooks = parseYamlText("lefthook.yml", input.lefthook) as Hooks;
    if (
        !(hooks["pre-push"]?.jobs ?? []).some(
            (job) => job.run === "mise run pre-push",
        )
    )
        faults.push("the pre-push hook does not run mise run pre-push");
    const depends = input.root["pre-push"]?.depends ?? [];
    for (const rule of FAST_RULES)
        if (!depends.some((task) => task.endsWith(rule)))
            faults.push(`pre-push does not check ${rule}`);
    for (const task of depends)
        if (!ranInCi(task, input))
            faults.push(`pre-push runs ${task}, which CI does not run`);
    return faults;
}

const PUSH: PushInput = {
    lefthook: LEFTHOOK,
    root: TASKS,
    folders: Object.fromEntries(
        ["shared", "architecture"].map((folder) => [
            folder,
            tasksOf(join(MONOREPO, folder, "mise.toml")),
        ]),
    ),
};

fitness("theFastRuleChecksRunBeforeAPushAndInCi", {
    check: prePushFaults,
    conforming: PUSH,
    violating: {
        input: {
            ...PUSH,
            lefthook: LEFTHOOK.replace(
                "mise run pre-push",
                "mise run secrets:check",
            ),
            root: {
                ...TASKS,
                "pre-push": {
                    depends: [
                        ...(TASKS["pre-push"]?.depends ?? []).filter(
                            (task) => !task.endsWith("naming:check"),
                        ),
                        "//shared:model:export",
                    ],
                },
            },
        },
        violations: [
            "the pre-push hook does not run mise run pre-push",
            "pre-push does not check naming:check",
            "pre-push runs //shared:model:export, which CI does not run",
        ],
    },
});

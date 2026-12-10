// The contracts between the downloads CI declares (.github/pipeline/downloads.cue) and the generated workflows:
// every job that installs a tool restores the cache of its downloads, and a pull request stacked on another branch
// runs only the jobs declared for it. Pure functions of the texts of the workflows and of the lock files of mise.
import {
    FileError,
    parseTomlText,
    parseYamlText,
} from "../../../core/src/index.ts";
import { readWorkflow, textOfValue } from "./workflow-view.ts";
import type { JobView } from "./workflow-view.ts";

export interface DeclaredDownload {
    readonly tools: readonly string[];
    readonly path: string;
    readonly githubApi: boolean;
}

export interface DeclaredDownloads {
    readonly downloads: Readonly<Record<string, DeclaredDownload>>;
    readonly defaultBranch: string;
    readonly fullRun: string;
    readonly stacked: Readonly<Record<string, readonly string[]>>;
}

/** The workflows by file name, and the tools each lock file of mise pins, by the folder that holds it ("." for the root). */
export interface CiTree {
    readonly workflows: ReadonlyMap<string, string>;
    readonly locks: ReadonlyMap<string, readonly string[]>;
}

const INSTALL_ACTION = "./.github/actions/install-tools";
const SETUP_ACTION = "jdx/mise-action@";
const RESTORES = ["actions/cache/restore@", "actions/cache@"];
const STARTED_BY_OTHERS = ["pull_request", "merge_group", "workflow_call"];

type Mapping = Readonly<Record<string, unknown>>;

function isMapping(value: unknown): value is Mapping {
    return typeof value === "object" && value !== null && !Array.isArray(value);
}

/** The tools a lock file of mise pins: the keys of its `tools` table. */
export function toolsOfLock(file: string, text: string): string[] {
    const lock = parseTomlText(file, text);
    if (!isMapping(lock) || !isMapping(lock["tools"]))
        throw new FileError(
            file,
            "tools",
            "a lock file of mise has a table of tools",
        );
    return Object.keys(lock["tools"]);
}

const lines = (text: string): string[] =>
    text
        .split("\n")
        .map((line) => line.trim())
        .filter((line) => line !== "");

function lockOf(locks: CiTree["locks"], folder: string): readonly string[] {
    return locks.get(folder) ?? [];
}

/** The tools a job installs, from the setup steps it names: a folder given as an input may be any folder. */
function installedBy(job: JobView, locks: CiTree["locks"]): Set<string> {
    const tools = new Set<string>();
    for (const step of job.steps) {
        if (step.uses === INSTALL_ACTION) {
            const folder = textOfValue(step.with["folder"]);
            const folders = folder.includes("${{")
                ? [...locks.keys()]
                : [".", folder];
            for (const f of folders)
                for (const tool of lockOf(locks, f)) tools.add(tool);
        } else if (step.uses.startsWith(SETUP_ACTION)) {
            const named = textOfValue(step.with["install_args"])
                .split(/\s+/)
                .filter((t) => t !== "");
            for (const tool of named.length > 0 ? named : lockOf(locks, "."))
                tools.add(tool);
        }
    }
    return tools;
}

function restoredPaths(job: JobView): Set<string> {
    return new Set(
        job.steps
            .filter((s) => RESTORES.some((r) => s.uses.startsWith(r)))
            .flatMap((s) => lines(textOfValue(s.with["path"]))),
    );
}

const passesToken = (job: JobView): boolean =>
    job.steps.some((s) => s.run !== "" && "GITHUB_TOKEN" in s.env);

// ---- everyJobThatInstallsAToolRestoresTheCacheOfItsDownloads -----------------------

export function downloadFaults(
    tree: CiTree,
    declared: DeclaredDownloads,
): string[] {
    const faults: string[] = [];
    for (const [name, text] of tree.workflows) {
        const workflow = readWorkflow(name, text);
        if (!STARTED_BY_OTHERS.some((t) => workflow.triggers.has(t))) continue;
        for (const job of workflow.jobs) {
            const installed = installedBy(job, tree.locks);
            const restored = restoredPaths(job);
            for (const [download, d] of Object.entries(declared.downloads)) {
                const tool = d.tools.find((t) => installed.has(t));
                if (tool === undefined) continue;
                if (!lines(d.path).every((p) => restored.has(p)))
                    faults.push(
                        `${name}: job ${job.id} installs ${tool} and does not restore the cache of ${download} (${lines(d.path).join(", ")}); add the restore of #Downloads of .github/pipeline/downloads.cue to the job`,
                    );
                if (d.githubApi && !passesToken(job))
                    faults.push(
                        `${name}: job ${job.id} installs ${tool}, whose download ${download} asks the GitHub API, and passes no GITHUB_TOKEN to a step it runs; pass the job's token`,
                    );
            }
        }
    }
    return faults;
}

// ---- aPullRequestStackedOnAnotherBranchRunsOnlyTheChecksOfWhatItTouches ------------

function pullRequestTrigger(name: string, text: string): Mapping | undefined {
    const document = parseYamlText(name, text);
    if (!isMapping(document) || !isMapping(document["on"])) return undefined;
    if (!("pull_request" in document["on"])) return undefined;
    const trigger = document["on"]["pull_request"];
    return isMapping(trigger) ? trigger : {};
}

export function stackedFaults(
    workflows: CiTree["workflows"],
    declared: DeclaredDownloads,
): string[] {
    const faults: string[] = [];
    for (const [name, text] of workflows) {
        const stem = name.replace(/\.yml$/, "");
        const allowed = declared.stacked[stem] ?? [];
        const jobs = readWorkflow(name, text).jobs;
        for (const id of allowed)
            if (!jobs.some((j) => j.id === id))
                faults.push(
                    `${name}: job ${id} is declared to run for a stacked pull request and does not exist; correct \`stacked\` in .github/pipeline/downloads.cue`,
                );
        const trigger = pullRequestTrigger(name, text);
        if (trigger === undefined) continue;
        const branches = trigger["branches"];
        if (
            Array.isArray(branches) &&
            branches.length === 1 &&
            branches[0] === declared.defaultBranch
        )
            continue;
        for (const job of jobs)
            if (
                !allowed.includes(job.id) &&
                !job.condition.includes(declared.fullRun)
            )
                faults.push(
                    `${name}: job ${job.id} runs for a pull request stacked on another branch; give it the condition fullRun, take pull requests only into the default branch (intoDefaultBranch), or declare it in \`stacked\` of .github/pipeline/downloads.cue`,
                );
    }
    return faults;
}

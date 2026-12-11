// Whether the plan of a change has anything to plan. The plan is a required check (the job `plan` of
// ci.yml), so it always ends in success or failure: when there is nothing to plan it succeeds and
// says why, so that a red plan is the only thing that blocks a merge. A doubt runs the plan.
import { type Context, finish, writeOutput } from "./context.ts";

export interface Scope {
    readonly run: boolean;
    readonly reason: string;
}

export interface ScopeInput {
    /** The event of the run: pull_request, merge_group, push, ... */
    readonly event: string;
    readonly repository: string;
    /** The repository the branch of a pull request lives in. */
    readonly headRepository?: string | undefined;
    /** The files the change touches, or `undefined` when it cannot be told. */
    readonly changed: readonly string[] | undefined;
}

// What a plan does not read in the folder: its documents, skills, model, requirements and tests, the
// Markdown files, and the two registers read by the due scan. The apply workflow's `paths` say the same.
const NOT_READ_FOLDERS = [
    "infrastructure/docs/",
    "infrastructure/skills/",
    "infrastructure/model/",
    "infrastructure/requirements/",
    "infrastructure/tests/",
];
const NOT_READ_FILES = [
    "infrastructure/configured-by-hand.yaml",
    "infrastructure/deadlines.yaml",
];
const READ_OUTSIDE = [
    ".github/workflows/plan.yml",
    ".github/actions/install-tools/",
];

/** Whether a plan reads the file: the folder of the pipeline but what it does not read, and the workflow and the action that run it. */
export function readsAPlan(file: string): boolean {
    if (READ_OUTSIDE.some((path) => file === path || file.startsWith(path)))
        return true;
    if (!file.startsWith("infrastructure/")) return false;
    return !(
        NOT_READ_FOLDERS.some((folder) => file.startsWith(folder)) ||
        NOT_READ_FILES.includes(file) ||
        file.endsWith(".md")
    );
}

export function planScope(input: ScopeInput): Scope {
    if (input.event === "push")
        return {
            run: false,
            reason: "a push to the main branch is planned by the Apply workflow",
        };
    if (
        input.event === "pull_request" &&
        input.headRepository !== input.repository
    )
        return {
            run: false,
            reason: "a pull request from a fork gets no plan and no token",
        };
    if (input.changed !== undefined && !input.changed.some(readsAPlan))
        return {
            run: false,
            reason: "no units changed: nothing this change touches is read by a plan",
        };
    return { run: true, reason: "a plan of the units this change touches" };
}

/** `mise run pipeline:check-scope`: reads the event from the environment and the change from git, writes `run=` for the steps after it. */
export function scope(context: Context): Promise<number> {
    return finish(context, () => {
        const env = context.env;
        const base = env["BASE"] ?? "";
        let changed: string[] | undefined;
        if (base !== "") {
            const diff = context.exec(
                "git",
                ["diff", "--name-only", base, "HEAD"],
                { cwd: context.root },
            );
            if (diff.status === 0)
                changed = diff.stdout.split("\n").filter((line) => line !== "");
        }
        const found = planScope({
            event: env["EVENT"] ?? "",
            repository: env["REPOSITORY"] ?? "",
            headRepository: env["HEAD_REPOSITORY"],
            changed,
        });
        writeOutput(context, `run=${found.run}`);
        context.out(`Plan of the changed units: ${found.reason}`);
    });
}

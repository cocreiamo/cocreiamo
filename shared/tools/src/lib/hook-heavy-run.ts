// The hook that protects a heavy run in progress (skills/protecting-heavy-runs): a push of a branch, or a
// return of its pull request to draft, cancels the run of the heavy suite that is building for it, so the
// command is refused while that run is in progress, naming the run to wait for. The heavy suite is the
// workflow of the pull request (`ci.yml`, whose concurrency cancels the superseded run). The state is read
// from the platform when a command that would cancel is seen, never assumed; when it cannot be read the
// command is let through, because a refusal on every push offline protects nothing (listed as not seen in
// shared/hooks/README.md).
import { run } from "../../../core/src/process.ts";
import type { Hook } from "./hooks.ts";
import { programOf, type Command } from "./shell-commands.ts";

export const HEAVY_WORKFLOW = "ci.yml";

/** The addresses of the heavy runs in progress on a branch; empty when none or when the state cannot be read. */
export type HeavyRuns = (branch: string | undefined) => readonly string[];

export const heavyRunsOnPlatform: HeavyRuns = (branch) => {
    let name = branch;
    if (name === undefined) {
        const head = run("git", ["branch", "--show-current"]);
        name = head.status === 0 ? head.stdout.trim() : "";
    }
    if (name === "") return [];
    const listed = run("gh", [
        "run",
        "list",
        "--workflow",
        HEAVY_WORKFLOW,
        "--branch",
        name,
        "--event",
        "pull_request",
        "--status",
        "in_progress",
        "--json",
        "url",
        "--jq",
        ".[].url",
    ]);
    return listed.status === 0
        ? listed.stdout.split("\n").filter((line) => line !== "")
        : [];
};

/** What a command cancels: the branch it pushes ("" for the current one), or undefined when it cancels nothing. */
function cancels(command: Command): { branch?: string } | undefined {
    const [first, second, ...rest] = command.words;
    const args = rest.filter((word) => !word.startsWith("-"));
    if (programOf(first) === "git" && second === "push") {
        if (rest.some((w) => w === "--dry-run" || w === "-n")) return undefined;
        const refspec = args[1];
        if (refspec === undefined) return {};
        const destination = refspec.includes(":")
            ? refspec.split(":").pop()
            : refspec;
        const branch = (destination ?? "").replace(/^refs\/heads\//, "");
        return branch === "" || branch === "HEAD" ? {} : { branch };
    }
    if (programOf(first) === "gh" && second === "pr") {
        const [verb] = args.slice(0, 1);
        const undo = rest.some((w) => w === "--undo");
        if ((verb === "ready" && undo) || verb === "convert-to-draft")
            return {};
    }
    return undefined;
}

export function heavyRunHook(runs: HeavyRuns): Hook {
    return {
        name: "refuse-push-during-heavy-run",
        judge(commands) {
            for (const command of commands) {
                const what = cancels(command);
                if (what === undefined) continue;
                const urls = runs(what.branch);
                if (urls.length > 0)
                    return `a heavy run is in progress (${urls.join(", ")}) and this command would cancel it: wait for it to finish, or push once the fixes are complete.`;
            }
            return undefined;
        },
    };
}

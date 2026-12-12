// The neutral hooks: the checks that stand between an agent and a mistake, written once for no tool
// (shared/hooks/README.md). A hook judges the simple commands of a command line and returns the one line
// that says what was refused and what to do, or nothing to allow. It knows nothing of any vendor.
import { refuseHookBypass } from "./hook-bypass.ts";
import { doorHookOf } from "./hook-door.ts";
import { heavyRunHook, heavyRunsOnPlatform } from "./hook-heavy-run.ts";
import { refuseHeavyLocalRun } from "./hook-local-heavy.ts";
import { realpathLike } from "./path-like.ts";
import { programOf, type Command } from "./shell-commands.ts";

export interface Hook {
    readonly name: string;
    readonly judge: (commands: readonly Command[]) => string | undefined;
}

const TEMPORARY_ROOT = /^(\/tmp|\/var\/tmp|\$TMPDIR|\$\{TMPDIR\})(\/.*)?$/;
const GLOB = /[*?[]/;
const ROOTS = [
    "/tmp",
    "/tmp/",
    "/var/tmp",
    "/var/tmp/",
    "$TMPDIR",
    "$TMPDIR/",
    "${TMPDIR}",
    "${TMPDIR}/",
];

function recursiveRemoval(args: readonly string[]): string | undefined {
    const recursive = args.some(
        (word) =>
            word === "--recursive" ||
            (!word.startsWith("--") && /^-.*[rR]/.test(word)),
    );
    if (!recursive) return undefined;
    for (const original of args) {
        let word = original.replace(/["']/g, "");
        while (word.includes("//")) word = word.replaceAll("//", "/");
        if (word.includes("..")) word = realpathLike(word);
        if (word.startsWith("-") || !TEMPORARY_ROOT.test(word)) continue;
        if (ROOTS.includes(word))
            return "rm -r of a temporary root removes other sessions' files: remove the directory you created, by its exact name.";
        if (GLOB.test(word))
            return `rm -r with a glob under a temporary root (${word}) hits other sessions' directories: create your own with mktemp -d and remove that one by its exact name.`;
    }
    return undefined;
}

export const refuseRecursiveRmOfTemporaryRoot: Hook = {
    name: "refuse-recursive-rm-of-temporary-root",
    judge(commands) {
        for (const command of commands) {
            if (programOf(command.words[0]) !== "rm") continue;
            const reason = recursiveRemoval(command.words.slice(1));
            if (reason !== undefined) return reason;
        }
        return undefined;
    },
};

export const refuseSleepLoop: Hook = {
    name: "refuse-sleep-loop",
    judge(commands) {
        const sleeping = commands.some(
            (c) => c.inLoop && programOf(c.words[0]) === "sleep",
        );
        return sleeping
            ? "a loop that polls with sleep waits by hope: wait on the event: use a command that exits when it happens."
            : undefined;
    },
};

export const refuseBarePython: Hook = {
    name: "refuse-bare-python",
    judge(commands) {
        const bare = commands.some((c) =>
            /^(python|python3|python3\.[0-9].*)$/.test(programOf(c.words[0])),
        );
        return bare
            ? "a bare python command runs outside the pinned tools: use the mise task that runs it."
            : undefined;
    },
};

const INSTEAD =
    "wait on the event with the waiting command of the repository if it has one; otherwise read once after a fixed wait, never in a loop.";
const READS = [
    "run view",
    "run list",
    "pr view",
    "pr checks",
    "pr status",
    "pr list",
];

export const refuseGithubPolling: Hook = {
    name: "refuse-github-polling",
    judge(commands) {
        for (const command of commands) {
            if (programOf(command.words[0]) !== "gh") continue;
            let rest = command.words.slice(1);
            while (rest.length > 0) {
                const word = rest[0] ?? "";
                if (word === "-R" || word === "--repo" || word === "--hostname")
                    rest = rest.slice(2);
                else if (word.startsWith("-")) rest = rest.slice(1);
                else break;
            }
            const subcommand = `${rest[0] ?? ""} ${rest[1] ?? ""}`;
            if (subcommand === "run watch")
                return `gh run watch polls GitHub by itself: ${INSTEAD}`;
            if (
                subcommand === "pr checks" &&
                rest
                    .slice(2)
                    .some((w) => w === "--watch" || w.startsWith("--watch="))
            )
                return `gh pr checks --watch polls GitHub by itself: ${INSTEAD}`;
            if (
                command.inLoop &&
                (READS.includes(subcommand) || subcommand.startsWith("api "))
            )
                return `a loop that reads GitHub polls it: ${INSTEAD}`;
        }
        return undefined;
    },
};

export { refuseHeavyLocalRun, refuseHookBypass };

/** A one-way door is refused unless a decision of the founder authorises it for the session. */
export const refuseDoorWithoutDecision: Hook = doorHookOf();

/** A push or a return to draft is refused while a heavy run of the branch is in progress. */
export const refusePushDuringHeavyRun: Hook = heavyRunHook(heavyRunsOnPlatform);

/** Every hook, in the order the adapter asks them. */
export const HOOKS: readonly Hook[] = [
    refuseBarePython,
    refuseDoorWithoutDecision,
    refuseGithubPolling,
    refuseHeavyLocalRun,
    refuseHookBypass,
    refusePushDuringHeavyRun,
    refuseRecursiveRmOfTemporaryRoot,
    refuseSleepLoop,
];

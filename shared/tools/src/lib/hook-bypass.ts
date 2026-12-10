// The hook that refuses the ways round the git hooks of the repository (skills/integrating-continuously;
// requirement aHookBypassIsRefusedToAnAgentSession): `--no-verify` (and `-n` of a commit), `-c core.hooksPath=`,
// `core.hooksPath` set to anything but the hooks of the repository, `LEFTHOOK=0` and `lefthook uninstall`.
// A check that blocks is lightened or fixed, never worked around; owners lift it with the break-glass of the
// session (hook-local-heavy.ts). Not seen: a configuration set through the environment of git
// (GIT_CONFIG_COUNT), or a hook file edited by hand.
import type { Hook } from "./hooks.ts";
import { BREAK_GLASS } from "./hook-local-heavy.ts";
import { programOf, type Command } from "./shell-commands.ts";

const REPOSITORY_HOOKS = [".git/hooks", ".git/hooks/"];
const INSTEAD =
    "a hook that blocks is fixed or made lighter by a pull request, never worked around; owners lift it with the break-glass of the session.";

function hooksPath(setting: string): string | undefined {
    const match = /^core\.hookspath=(.*)$/i.exec(setting);
    return match === null ? undefined : (match[1] ?? "");
}

function gitBypass(words: readonly string[]): string | undefined {
    const [, ...args] = words;
    for (const [index, word] of args.entries()) {
        if (word === "--no-verify") return "--no-verify skips the git hooks";
        if (word === "-c" || word === "--config-env") {
            const value = hooksPath(args[index + 1] ?? "");
            if (value !== undefined && !REPOSITORY_HOOKS.includes(value))
                return `-c core.hooksPath=${value} points git away from the hooks of the repository`;
        }
        if (word.toLowerCase().startsWith("--config-env=")) {
            const value = hooksPath(word.slice("--config-env=".length));
            if (value !== undefined)
                return "core.hooksPath set through the environment skips the git hooks";
        }
    }
    const subcommand = args.find(
        (word, index) => !word.startsWith("-") && args[index - 1] !== "-c",
    );
    if (
        subcommand === "commit" &&
        args.some((word) => /^-[a-zA-Z]*n[a-zA-Z]*$/.test(word))
    )
        return "git commit -n is --no-verify";
    if (subcommand === "config") {
        const at = args.findIndex(
            (word) => word.toLowerCase() === "core.hookspath",
        );
        if (at >= 0) {
            const value = args
                .slice(at + 1)
                .find((word) => !word.startsWith("-"));
            const reading = args.some((word) =>
                ["--get", "--unset", "--unset-all", "--get-all"].includes(word),
            );
            if (
                value !== undefined &&
                !reading &&
                !REPOSITORY_HOOKS.includes(value)
            )
                return `core.hooksPath set to ${value} points git away from the hooks of the repository`;
        }
    }
    return undefined;
}

function bypass(command: Command): string | undefined {
    const [first = "", second] = command.words;
    const program = programOf(first);
    if (program === "git") return gitBypass(command.words);
    if (program === "lefthook" && second === "uninstall")
        return "lefthook uninstall removes the git hooks";
    const assignment = /^LEFTHOOK=(.*)$/.exec(first);
    if (assignment !== null && ["0", "false", ""].includes(assignment[1] ?? ""))
        return "LEFTHOOK=0 switches the git hooks off";
    return undefined;
}

export const refuseHookBypass: Hook = {
    name: "refuse-hook-bypass",
    judge(commands) {
        if ((process.env[BREAK_GLASS] ?? "") !== "") return undefined;
        for (const command of commands) {
            const reason = bypass(command);
            if (reason !== undefined) return `${reason}: ${INSTEAD}`;
        }
        return undefined;
    },
};

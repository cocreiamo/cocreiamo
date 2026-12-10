// The hook that refuses the ways round the git hooks of the repository (skills/integrating-continuously;
// requirement aHookBypassIsRefusedToAnAgentSession): `--no-verify` (and `-n` of a commit), `-c core.hooksPath=`,
// `core.hooksPath` set to anything but the hooks of the repository (also through GIT_CONFIG_KEY_n and
// GIT_CONFIG_PARAMETERS), `LEFTHOOK=0`, `lefthook uninstall` and a write to `.git/hooks` or to the lefthook
// configuration from a command of the session.
// A check that blocks is lightened or fixed, never worked around; owners lift it with the break-glass of the
// session (hook-local-heavy.ts). Not seen: a configuration set through the environment of git
// a hook file written by a program the list of writers does not name, or a path built from a variable.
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

const WRITERS = [
    "rm",
    "mv",
    "cp",
    "ln",
    "chmod",
    "tee",
    "install",
    "truncate",
    "dd",
    "sed",
    "perl",
    "touch",
    "unlink",
    "rmdir",
    "rsync",
    "patch",
    "ed",
];
const REDIRECTS = [">", ">>", ">|", "&>", "&>>"];
const HOOK_FILES = /(^|\/)\.git\/hooks(\/|$)/;
const LEFTHOOK_CONFIG = /(^|\/)\.?lefthook(-local)?\.(ya?ml|json|toml)$/;
const GIT_CONFIG_KEY = /^GIT_CONFIG_KEY_\d+=core\.hookspath$/i;

function protectedFile(word: string): boolean {
    const path = word.replace(/^of=/, "");
    return HOOK_FILES.test(path) || LEFTHOOK_CONFIG.test(path);
}

/** A write to the git hooks or to the configuration of the hook manager: it changes by a reviewed change, never from a command of the session. */
function hookFileWrite(command: Command): string | undefined {
    const [first = "", ...rest] = command.words;
    const writes = REDIRECTS.includes(first)
        ? rest
        : WRITERS.includes(programOf(first))
          ? rest
          : [];
    const target = writes.find(protectedFile);
    return target === undefined
        ? undefined
        : `a write to ${target} changes the git hooks outside a reviewed change`;
}

function gitEnvironment(word: string): string | undefined {
    if (/^GIT_CONFIG_(GLOBAL|SYSTEM)=/i.test(word))
        return "GIT_CONFIG_GLOBAL and GIT_CONFIG_SYSTEM point git at another configuration, which can set core.hooksPath";
    if (/^GIT_CONFIG_COUNT=/i.test(word))
        return "GIT_CONFIG_COUNT starts a configuration given through the environment, which can set core.hooksPath";
    if (GIT_CONFIG_KEY.test(word))
        return "core.hooksPath set through GIT_CONFIG_KEY skips the git hooks";
    if (/^GIT_CONFIG_PARAMETERS=.*hookspath/i.test(word))
        return "core.hooksPath set through GIT_CONFIG_PARAMETERS skips the git hooks";
    return undefined;
}

function bypass(command: Command): string | undefined {
    const [first = "", second] = command.words;
    const program = programOf(first);
    const environment = gitEnvironment(first);
    if (environment !== undefined) return environment;
    const written = hookFileWrite(command);
    if (written !== undefined) return written;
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

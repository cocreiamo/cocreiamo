// The hook that keeps an agent session from running a heavy verification on the shared workstation: the
// whole test suite, the aggregate check tasks and every Bazel build or test. CI runs them
// (skills/verifying-hosted-first); a session runs only the tests of the files it touched. It reads the words
// of each command, never its text. Owners lift it with the break-glass of the session: the variable below,
// set in the environment the session starts from, which a command of the session cannot change.
import { programOf, type Command } from "./shell-commands.ts";
import type { Hook } from "./hooks.ts";

export const BREAK_GLASS = "COCREIAMO_OWNER_BREAK_GLASS";

const PUSH_TO_CI =
    "push the branch and let CI judge; locally run only `vitest related <files> --run`, `vitest run <test files>` or `tsc --noEmit -p <package>`.";

/** Mise tasks that run a whole verification or wrap Bazel. */
const HEAVY_TASK =
    /^(\/\/[\w./-]*:)?(check|test|ci)$|^typed:(check|test)$|^bazel/;
const BAZEL_BUILDS = ["build", "test", "coverage"];
const TEST_FILE = /\.(test|spec)\.[cm]?[jt]sx?$/;
const WRAPPERS = ["npx", "pnpx", "bunx"];

function positionals(args: readonly string[]): string[] {
    return args.filter((word) => !word.startsWith("-"));
}

function vitest(args: readonly string[]): string | undefined {
    const rest = positionals(args);
    const first = rest[0];
    if (first === "related") {
        return rest.length > 1
            ? undefined
            : "vitest related with no file runs the whole suite";
    }
    const files = (first === "run" ? rest.slice(1) : rest).filter((word) =>
        TEST_FILE.test(word),
    );
    return files.length > 0
        ? undefined
        : "vitest without `related` or explicit test files runs the whole suite";
}

function bazel(args: readonly string[]): string | undefined {
    const [subcommand] = positionals(args);
    if (subcommand === undefined) return undefined;
    if (BAZEL_BUILDS.includes(subcommand))
        return `bazel ${subcommand} builds on the shared workstation`;
    if (subcommand === "run" && args.some((word) => /test/.test(word)))
        return "bazel run of a test target tests on the shared workstation";
    return undefined;
}

function mise(args: readonly string[]): string | undefined {
    const [verb, ...rest] = args.filter((word) => !word.startsWith("-"));
    if (verb === "exec" || verb === "x") {
        const after = args.indexOf("--");
        return after < 0 ? undefined : judgeWords(args.slice(after + 1));
    }
    const task = verb === "run" || verb === "r" ? rest[0] : undefined;
    if (task !== undefined && HEAVY_TASK.test(task))
        return `the task ${task} runs a whole verification`;
    return undefined;
}

function packageManager(
    program: string,
    args: readonly string[],
): string | undefined {
    const [verb, second] = positionals(args);
    if (verb === "test" || verb === "t")
        return `${program} test runs the whole suite`;
    if ((verb === "run" || verb === "run-script") && second === "test")
        return `${program} run test runs the whole suite`;
    if (verb === "exec" || verb === "dlx") {
        const at = args.indexOf(verb);
        return judgeWords(args.slice(at + 1).filter((w) => w !== "--"));
    }
    return undefined;
}

function judgeWords(words: readonly string[]): string | undefined {
    const [first = "", ...args] = words;
    const program = programOf(first);
    if (WRAPPERS.includes(program))
        return judgeWords(args.filter((w, i) => i > 0 || !w.startsWith("-")));
    switch (program) {
        case "vitest":
            return vitest(args);
        case "bazel":
        case "bazelisk":
            return bazel(args);
        case "mise":
            return mise(args);
        case "npm":
        case "pnpm":
        case "yarn":
        case "bun":
            return packageManager(program, args);
        default:
            return undefined;
    }
}

export const refuseHeavyLocalRun: Hook = {
    name: "refuse-heavy-local-run",
    judge(commands: readonly Command[]) {
        if ((process.env[BREAK_GLASS] ?? "") !== "") return undefined;
        for (const command of commands) {
            const reason = judgeWords(command.words);
            if (reason !== undefined)
                return `${reason}: ${PUSH_TO_CI} (owners lift this with ${BREAK_GLASS} in the environment of the session, \`skills/providing-a-break-glass\`)`;
        }
        return undefined;
    },
};

// The neutral hooks and their adapter, run for real: the cases need the shell parser (shfmt) of the machine.
import { commandRunner } from "../../../core/src/process.ts";
import {
    chmodSync,
    mkdirSync,
    mkdtempSync,
    readdirSync,
    readFileSync,
    rmSync,
    writeFileSync,
} from "node:fs";
import { homedir } from "node:os";
import { delimiter, join } from "node:path";
import { afterAll, describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import {
    contractFaults,
    type ContractInput,
} from "../../src/lib/hook-contract.ts";
import { judgeText } from "../../src/lib/hook-run.ts";
import {
    HOOKS,
    refuseBarePython,
    refuseDoorWithoutDecision,
    refuseGithubPolling,
    refuseHeavyLocalRun,
    refuseHookBypass,
    refusePushDuringHeavyRun,
    refuseRecursiveRmOfTemporaryRoot,
    refuseSleepLoop,
} from "../../src/lib/hooks.ts";
import { findTool } from "../../src/lib/shell-commands.ts";
import {
    allMismatched,
    cases,
    inverted,
    mismatches,
    refusedBy,
    SLEEP,
    type Table,
} from "../helpers/hook-judging.ts";
import {
    BARE_PYTHON_ALLOWED,
    BARE_PYTHON_REFUSED,
    LOOP_ALLOWED,
    LOOP_REFUSED,
    LOOPS_OF_READS,
    NEVER_REFUSED,
    RM_ALLOWED,
    RM_REFUSED,
    WATCHES,
} from "../helpers/hook-cases.ts";

const BIN = join(import.meta.dirname, "../../src/bin");

/** A hook binary run as a process, the way an adapter or a person calls it. */
function runBin(
    file: string,
    input: string,
    options: { cwd?: string; path?: string } = {},
) {
    return commandRunner.run(process.execPath, [join(BIN, file)], {
        input,
        ...(options.cwd === undefined ? {} : { cwd: options.cwd }),
        env: {
            ...process.env,
            ...(options.path === undefined ? {} : { PATH: options.path }),
        },
    });
}

const directories: string[] = [];
function execDirectory(): string {
    const base = join(homedir(), ".cache", "cocreiamo-hooks-tests");
    mkdirSync(base, { recursive: true });
    const directory = mkdtempSync(join(base, "run-"));
    directories.push(directory);
    return directory;
}
afterAll(() => {
    for (const directory of directories)
        rmSync(directory, { recursive: true, force: true });
});

function table(
    hook: typeof refuseSleepLoop,
    refused: readonly string[],
    allowed: readonly string[],
): Table {
    return {
        judge: refusedBy(hook),
        refused: cases(refused),
        allowed: cases(allowed),
    };
}

// ---- a hook refuses a temporary root removed, or a glob under one ----------------

const removal = table(refuseRecursiveRmOfTemporaryRoot, RM_REFUSED, RM_ALLOWED);

describe("hook-refuses-recursive-removal-of-temporary-root", () => {
    test("test_hook_refuses_recursive_removal_of_temporary_root", () => {
        expect(mismatches(removal)).toEqual([]);
    });

    test("a parser that fails or says nothing never lets a command through, and a warning changes nothing", () => {
        const directory = execDirectory();
        const real = findTool("shfmt");
        const stand = (body: string): string => {
            const file = join(directory, "shfmt");
            writeFileSync(file, `#!/bin/sh\n${body}\n`);
            chmodSync(file, 0o755);
            return `${directory}${delimiter}${process.env["PATH"] ?? ""}`;
        };
        for (const body of [
            "exit 1",
            "exit 0",
            "echo 'warning: odd' >&2; exit 1",
        ]) {
            const result = runBin(
                "hook-refuse-recursive-rm-of-temporary-root.ts",
                "rm -rf /tmp/*",
                {
                    path: stand(body),
                },
            );
            expect(result.status, body).toBe(2);
            expect(result.stderr.trim().split("\n")).toHaveLength(1);
        }
        const warned = `echo 'warning: odd' >&2; exec ${real} "$@"`;
        const hook = "hook-refuse-recursive-rm-of-temporary-root.ts";
        expect(
            runBin(hook, "rm -rf /tmp/*", { path: stand(warned) }).status,
        ).toBe(2);
        expect(runBin(hook, "echo hi", { path: stand(warned) }).status).toBe(0);
    });
});

fitness("hookRefusesRecursiveRemovalOfTemporaryRoot", {
    check: mismatches,
    conforming: removal,
    violating: {
        input: { ...removal, judge: inverted(removal.judge) },
        violations: allMismatched(removal.refused, removal.allowed),
    },
});

// ---- a hook refuses a loop that waits by sleeping -------------------------------------

const sleeping = table(refuseSleepLoop, LOOP_REFUSED, LOOP_ALLOWED);

fitness("hookRefusesSleepLoops", {
    check: mismatches,
    conforming: sleeping,
    violating: {
        input: { ...sleeping, judge: inverted(sleeping.judge) },
        violations: allMismatched(sleeping.refused, sleeping.allowed),
    },
});

// ---- a hook refuses an interpreter run bare -------------------------------------------

const bare = table(refuseBarePython, BARE_PYTHON_REFUSED, BARE_PYTHON_ALLOWED);

fitness("hookRefusesBarePython", {
    check: mismatches,
    conforming: bare,
    violating: {
        input: { ...bare, judge: inverted(bare.judge) },
        violations: allMismatched(bare.refused, bare.allowed),
    },
});

// ---- a hook refuses polling GitHub ------------------------------------------------------

const polling = refusedBy(refuseGithubPolling);

describe("hook-refuses-platform-polling", () => {
    test("test_hook_refuses_platform_polling", () => {
        expect(
            mismatches({
                judge: polling,
                refused: cases(LOOPS_OF_READS),
                allowed: [],
            }),
        ).toEqual([]);
        expect(
            mismatches({
                judge: polling,
                refused: cases(WATCHES),
                allowed: [],
            }),
        ).toEqual([]);
        expect(
            mismatches({
                judge: polling,
                refused: [],
                allowed: cases(NEVER_REFUSED),
            }),
        ).toEqual([]);
    });

    test("the message says to wait on the event or read once, and names no task of a repository, wherever it runs", () => {
        const directory = execDirectory();
        const waiting = join(directory, "with-wait-task");
        mkdirSync(join(waiting, "mise-tasks", "agents"), { recursive: true });
        mkdirSync(join(waiting, "sub"));
        writeFileSync(
            join(waiting, "mise-tasks", "agents", "wait"),
            "#!/usr/bin/env bash\n",
        );
        expect(commandRunner.run("git", ["init", "-q", waiting]).status).toBe(
            0,
        );
        for (const cwd of [directory, waiting, join(waiting, "sub")]) {
            const result = runBin(
                "hook-refuse-github-polling.ts",
                "gh run watch 1",
                { cwd },
            );
            expect(result.status).toBe(2);
            expect(result.stderr).toContain(
                "waiting command of the repository if it has one",
            );
            expect(result.stderr).toContain("read once after a fixed wait");
            expect(result.stderr).not.toContain("agents:wait");
        }
    });
});

fitness("hookRefusesPlatformPolling", {
    check: mismatches,
    conforming: {
        judge: polling,
        refused: cases(WATCHES),
        allowed: cases(NEVER_REFUSED),
    },
    violating: {
        input: {
            judge: inverted(polling),
            refused: ["gh run watch 1"],
            allowed: ["gh run view 1"],
        },
        violations: allMismatched(["gh run watch 1"], ["gh run view 1"]),
    },
});

// ---- every hook follows the neutral contract ------------------------------------------

function readDirectory(
    directory: string,
    wanted: (name: string) => boolean,
): Record<string, string> {
    return Object.fromEntries(
        readdirSync(directory)
            .filter(wanted)
            .map((name) => [name, readFileSync(join(directory, name), "utf8")]),
    );
}

const lib = join(import.meta.dirname, "../../src/lib");
const real: ContractInput = {
    hooks: HOOKS.map((hook) => hook.name),
    bins: readDirectory(BIN, (name) => name.startsWith("hook-")),
    neutralSources: {
        "hooks.ts": readFileSync(join(lib, "hooks.ts"), "utf8"),
        "shell-commands.ts": readFileSync(
            join(lib, "shell-commands.ts"),
            "utf8",
        ),
        "hook-run.ts": readFileSync(join(lib, "hook-run.ts"), "utf8"),
    },
    // A hook found in HOOKS without its table above is the violation: it would be untested.
    tried: [
        refuseRecursiveRmOfTemporaryRoot,
        refuseSleepLoop,
        refuseBarePython,
        refuseGithubPolling,
        // Their tables are in hooks-session.test.ts.
        refuseDoorWithoutDecision,
        refuseHeavyLocalRun,
        refuseHookBypass,
        refusePushDuringHeavyRun,
    ].map((hook) => hook.name),
    allowsEmpty: Object.fromEntries(
        HOOKS.map((hook) => [hook.name, judgeText(hook, "") === undefined]),
    ),
};

describe("hooks-follow-the-neutral-contract", () => {
    test("every binary allows an empty command with no output", () => {
        for (const hook of HOOKS) {
            const result = runBin(`hook-${hook.name}.ts`, "");
            expect(result.status, hook.name).toBe(0);
            expect(result.stderr, hook.name).toBe("");
        }
    });
});

fitness("hooksFollowTheNeutralContract", {
    check: contractFaults,
    conforming: real,
    violating: {
        input: {
            hooks: ["refuse-x"],
            bins: { "hook-refuse-y.ts": "tool_input" },
            neutralSources: { "x.ts": "payload.tool_input.command" },
            tried: ["refuse-z"],
            allowsEmpty: { "refuse-x": false },
        },
        violations: [
            "refuse-x has no binary hook-refuse-x.ts",
            "refuse-x is tried by no test",
            "refuse-x does not allow an empty command",
            "hook-refuse-y.ts is a binary of no registered hook",
            "refuse-z is tried but is not a hook",
            "x.ts reads the input format of a tool",
        ],
    },
});

// ---- the binaries of the adapter and of a hook, end to end ----------------------------

const payload = (command: string) =>
    JSON.stringify({
        tool_name: "Bash",
        tool_input: { command, description: "harmless" },
    });

describe("the binaries run as the tools call them", () => {
    test("the adapter blocks what a hook refuses, with the hook named, and allows the rest", () => {
        const blocked = runBin("hook-pre-bash.ts", payload("rm -rf /tmp/*"));
        expect(blocked.status).toBe(2);
        expect(blocked.stderr).toContain(
            "refuse-recursive-rm-of-temporary-root",
        );
        expect(blocked.stderr.trim().split("\n")).toHaveLength(1);
        expect(runBin("hook-pre-bash.ts", payload("echo fine")).status).toBe(0);
        expect(
            runBin(
                "hook-pre-bash.ts",
                payload(`while true; do ${SLEEP} 1; done`),
            ).status,
        ).toBe(2);
    });

    test("a refusal is exit 2 with one line on the error output, in every binary", () => {
        const refusing: [string, string][] = [
            ["hook-refuse-sleep-loop.ts", `while true; do ${SLEEP} 1; done`],
            ["hook-refuse-bare-python.ts", "python3 x.py"],
            ["hook-refuse-github-polling.ts", "gh run watch 1"],
            ["hook-refuse-recursive-rm-of-temporary-root.ts", "rm -rf /tmp"],
            ["hook-refuse-door-without-decision.ts", "gh release delete v1"],
            ["hook-refuse-heavy-local-run.ts", "mise run check"],
        ];
        for (const [file, command] of refusing) {
            const result = runBin(file, command);
            expect(result.status, file).toBe(2);
            expect(result.stdout).toBe("");
            expect(result.stderr.trim().split("\n"), file).toHaveLength(1);
        }
    });
});

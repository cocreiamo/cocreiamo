// capped: runs a command under a cap on the processes and the memory it may use, so a runaway cannot take
// the machine down: `node capped.ts -- <command> <arguments>`. Where `systemd-run` is there (a Linux user
// session) the command runs in a scope of its own with TasksMax and MemoryMax; in CI (the runner is the
// cap) and where it is not, the command runs as it is. The cap belongs to the tooling: the root tasks
// that run tests or builds start them through this, so nobody has to remember it.
import { main } from "../../../core/src/command.ts";
import { commandRunner } from "../../../core/src/process.ts";

export const TASKS_MAX = "2500";
export const MEMORY_MAX = "8G";
/** Two hours: a full build of a cold cache is long, and a hang is not allowed to be longer. */
const LIMIT_MS = 2 * 60 * 60 * 1000;

/** The command to start: the given one, wrapped in a scope when the cap can be set. */
export function cappedCommand(
    command: readonly string[],
    env: NodeJS.ProcessEnv,
    hasSystemdRun: boolean,
): string[] {
    if (
        env["CI"] === "true" ||
        env["GITHUB_ACTIONS"] === "true" ||
        !hasSystemdRun
    )
        return [...command];
    return [
        "systemd-run",
        "--user",
        "--scope",
        "--quiet",
        "-p",
        `TasksMax=${TASKS_MAX}`,
        "-p",
        `MemoryMax=${MEMORY_MAX}`,
        "--",
        ...command,
    ];
}

if (import.meta.main) {
    await main(() => {
        const at = process.argv.indexOf("--");
        const command = process.argv.slice(at < 0 ? 2 : at + 1);
        if (command.length === 0)
            throw new Error("usage: capped.ts -- <command> [arguments]");
        const probe = commandRunner.run(
            "systemd-run",
            ["--user", "--version"],
            {
                stdio: "ignore",
            },
        );
        const [program, ...args] = cappedCommand(
            command,
            process.env,
            probe.status === 0,
        );
        const result = commandRunner.run(program ?? "", args, {
            stdio: "inherit",
            timeout: LIMIT_MS,
        });
        if (result.error !== undefined) throw result.error;
        process.exitCode = result.status ?? 1;
    });
}

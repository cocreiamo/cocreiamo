// Running another program from typed code: never through a shell, the arguments one by one, a failure that says what ran.
import { execFileSync, spawnSync } from "node:child_process";

export interface RunOptions {
    readonly cwd?: string;
    readonly env?: Readonly<Record<string, string>>;
    readonly input?: string;
}

/** Runs `program` with `args` and returns its standard output; throws with the command and its error output on a non-zero exit. */
export function capture(
    program: string,
    args: readonly string[],
    options: RunOptions = {},
): string {
    const result = spawnSync(program, [...args], {
        encoding: "utf8",
        ...(options.cwd === undefined ? {} : { cwd: options.cwd }),
        ...(options.env === undefined
            ? {}
            : { env: { ...process.env, ...options.env } }),
        ...(options.input === undefined ? {} : { input: options.input }),
        maxBuffer: 256 * 1024 * 1024,
    });
    if (result.error !== undefined)
        throw new Error(`${program} could not start: ${result.error.message}`);
    if (result.status !== 0) {
        throw new Error(
            `${[program, ...args].join(" ")} failed with ${String(result.status)}:\n${result.stderr}`,
        );
    }
    return result.stdout;
}

/** Runs `program` with the output of this process, for a command that is a step of a workflow. */
export function stream(
    program: string,
    args: readonly string[],
    options: RunOptions = {},
): void {
    execFileSync(program, [...args], {
        stdio: "inherit",
        ...(options.cwd === undefined ? {} : { cwd: options.cwd }),
        ...(options.env === undefined
            ? {}
            : { env: { ...process.env, ...options.env } }),
    });
}

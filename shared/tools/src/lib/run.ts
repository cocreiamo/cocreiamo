// Running a program for its exit status, and what the commands that call the platform share. The
// output of the program is the output of this process; nothing goes through a shell.
import { commandRunner, spawn } from "../../../core/src/process.ts";
import { accessSync, constants } from "node:fs";
import { delimiter, join } from "node:path";
import { Writable } from "node:stream";

export interface StatusOptions {
    readonly cwd?: string;
    readonly env?: Readonly<Record<string, string>>;
    readonly quiet?: boolean;
}

/** The exit status of `program`; a program that cannot start is an error, not a status. */
export function statusOf(
    program: string,
    args: readonly string[],
    options: StatusOptions = {},
): number {
    const result = commandRunner.run(program, [...args], {
        stdio: options.quiet === true ? "ignore" : "inherit",
        ...(options.cwd === undefined ? {} : { cwd: options.cwd }),
        ...(options.env === undefined
            ? {}
            : { env: { ...process.env, ...options.env } }),
    });
    if (result.error !== undefined)
        throw new Error(`${program} could not start: ${result.error.message}`);
    return result.status ?? 1;
}

/** Whether `program` exits with 0, its output thrown away (`cmd > /dev/null 2>&1`). */
export function succeeds(
    program: string,
    args: readonly string[],
    options: StatusOptions = {},
): boolean {
    try {
        return statusOf(program, args, { ...options, quiet: true }) === 0;
    } catch {
        return false;
    }
}

/** The first file called `name` that is executable on the path (`command -v`), or undefined. */
export function findOnPath(
    name: string,
    path: string = process.env["PATH"] ?? "",
): string | undefined {
    for (const folder of path.split(delimiter)) {
        if (folder === "") continue;
        const candidate = join(folder, name);
        try {
            accessSync(candidate, constants.X_OK);
            return candidate;
        } catch {
            // not here
        }
    }
    return undefined;
}

/**
 * Runs `program` with `secret` on its file descriptor 3, for a tool that reads a token from
 * `file:///dev/fd/3`: the token is never a file on disk and never an argument. Resolves to the exit status.
 */
export function statusWithSecretOnFd3(
    program: string,
    args: readonly string[],
    secret: string,
    options: StatusOptions = {},
): Promise<number> {
    return new Promise((resolve, reject) => {
        const child = spawn(program, [...args], {
            stdio: ["inherit", "inherit", "inherit", "pipe"],
            ...(options.env === undefined
                ? {}
                : { env: { ...process.env, ...options.env } }),
        });
        child.on("error", (error) => {
            reject(new Error(`${program} could not start: ${error.message}`));
        });
        child.on("close", (code) => {
            resolve(code ?? 1);
        });
        const descriptor = child.stdio[3];
        if (descriptor instanceof Writable) {
            descriptor.on("error", () => {
                // the tool closed the descriptor before reading it all: its exit status says why
            });
            descriptor.end(`${secret}
`);
        }
    });
}

/**
 * The git configuration that gives a token to git through the environment of one process: never a
 * file, never a command line, never a URL. `env` is the environment it is added to.
 */
export function gitTokenEnvironment(
    token: string,
    env: Readonly<Record<string, string | undefined>> = process.env,
): Record<string, string> {
    const header = Buffer.from(`x-access-token:${token}`).toString("base64");
    const n = Number.parseInt(env["GIT_CONFIG_COUNT"] ?? "0", 10) || 0;
    return {
        [`GIT_CONFIG_KEY_${String(n)}`]: "http.https://github.com/.extraheader",
        [`GIT_CONFIG_VALUE_${String(n)}`]: `Authorization: basic ${header}`,
        GIT_CONFIG_COUNT: String(n + 1),
    };
}

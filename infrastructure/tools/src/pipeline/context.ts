// What every command of the pipeline shares: the one object that holds what a command touches
// outside its own memory (programs, the network, the environment, the printed lines), so a test
// hands it fakes and nothing real ever starts.
import { commandRunner } from "../../../../shared/core/src/process.ts";
import { appendFileSync, mkdirSync } from "node:fs";

export interface ExecResult {
    readonly status: number;
    readonly stdout: string;
    readonly stderr: string;
}

export interface ExecOptions {
    readonly cwd?: string;
    readonly input?: string;
    readonly env?: Readonly<Record<string, string>>;
}

export interface Context {
    /** The folder `infrastructure/` (or the root of a throwaway tree). */
    readonly root: string;
    /** The folder the command was started in. */
    readonly cwd: string;
    /** The environment of the command; credentials are put here and nowhere else. */
    readonly env: Record<string, string | undefined>;
    /** Runs a program (never through a shell) with the environment of the context merged in. */
    exec(
        program: string,
        args: readonly string[],
        options?: ExecOptions,
    ): ExecResult;
    fetch: typeof fetch;
    out(line: string): void;
    err(line: string): void;
    now(): Date;
}

/** A command that ends early, with the code it ends with. */
export class Exit extends Error {
    readonly code: number;
    constructor(code: number, message = "") {
        super(message);
        this.name = "Exit";
        this.code = code;
    }
}

/** Runs the body of a command and returns its exit code; a refusal prints its line on the error output. */
export async function finish(
    context: Context,
    body: () => number | void | Promise<number | void>,
): Promise<number> {
    try {
        return (await body()) ?? 0;
    } catch (error) {
        if (error instanceof Exit) {
            if (error.message !== "") context.err(error.message);
            return error.code;
        }
        throw error;
    }
}

export function refuse(code: number, message: string): never {
    throw new Exit(code, message);
}

/** The environment of a program: that of the context, then what the call adds, with no unset value. */
export function environmentOf(
    context: Context,
    extra: Readonly<Record<string, string>> = {},
): Record<string, string> {
    const merged: Record<string, string | undefined> = {
        ...context.env,
        ...extra,
    };
    return Object.fromEntries(
        Object.entries(merged).filter(
            (entry): entry is [string, string] => entry[1] !== undefined,
        ),
    );
}

/** The folders the environment names that a tool refuses to start without, rather than create: OpenTofu stops on a missing plugin cache. */
export const FOLDERS_A_TOOL_NEEDS = ["TF_PLUGIN_CACHE_DIR"] as const;

/** Creates every folder of FOLDERS_A_TOOL_NEEDS the environment names, so a fresh checkout runs as a warm one. */
export function prepareFolders(
    env: Readonly<Record<string, string | undefined>>,
): void {
    for (const name of FOLDERS_A_TOOL_NEEDS) {
        const folder = env[name];
        if (folder !== undefined && folder !== "")
            mkdirSync(folder, { recursive: true });
    }
}

/** The context of a real run; every program it starts finds the folders of FOLDERS_A_TOOL_NEEDS. */
export function realContext(root: string, cwd = process.cwd()): Context {
    const context: Context = {
        root,
        cwd,
        env: { ...process.env },
        exec(program, args, options = {}) {
            const env = environmentOf(context, options.env);
            prepareFolders(env);
            const result = commandRunner.run(program, [...args], {
                cwd: options.cwd ?? cwd,
                env,
                maxBuffer: 256 * 1024 * 1024,
                ...(options.input === undefined
                    ? {}
                    : { input: options.input }),
            });
            if (result.error !== undefined) {
                return {
                    status: 127,
                    stdout: "",
                    stderr: `${program} could not start: ${result.error.message}`,
                };
            }
            return {
                status: result.status ?? 1,
                stdout: result.stdout,
                stderr: result.stderr,
            };
        },
        fetch: (input, init) => fetch(input, init),
        out: (line) => console.log(line),
        err: (line) => console.error(line),
        now: () => new Date(),
    };
    return context;
}

/** The folder of the pipeline: the one mise names, or the one the file system says. */
export function rootOf(env: NodeJS.ProcessEnv = process.env): string {
    return env["MISE_PROJECT_ROOT"] ?? process.cwd();
}

/** A line for the file GitHub reads the outputs of a step from, when there is one. */
export function writeOutput(context: Context, line: string): void {
    const target = context.env["GITHUB_OUTPUT"];
    if (target !== undefined && target !== "")
        appendFileSync(target, `${line}\n`);
}

/** A context that keeps what it prints, for a command another one calls. */
export function capturing(context: Context): {
    context: Context;
    lines: string[];
} {
    const lines: string[] = [];
    return {
        context: {
            ...context,
            out: (line) => lines.push(line),
            err: (line) => lines.push(line),
        },
        lines,
    };
}

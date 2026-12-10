// The one place a TypeScript tool starts another program. Nothing else imports `node:child_process`
// (the Oxlint rule `no-restricted-imports`, .oxlintrc.json), so what must hold of every child holds here:
//
//   - Node is `process.execPath`, never the name `node`: under a Bazel `js_binary` the name is the
//     launcher script of rules_js, which stands first on the PATH of every child and can start itself
//     again without end;
//   - any other program is resolved once, on a PATH from which the folders of that launcher are removed,
//     and started by its absolute path;
//   - the environment a child gets has no variable of that launcher, and its PATH no folder of it;
//   - a child that runs too long is killed (a limit of ten minutes unless the caller gives its own);
//   - only so many children run at once (the asynchronous ones); one more is refused, not queued, so a
//     loop that starts programs stops at the limit, not at the limit of the machine.
//
// It imports nothing of this repository, so a Bazel target that needs only it carries one file.
import * as child from "node:child_process";
import { accessSync, constants, realpathSync } from "node:fs";
import { delimiter, isAbsolute, join } from "node:path";

/** The most children that run at once, asynchronously started. */
export const MAX_CHILDREN = 16;
/** How long a child may run before it is killed, in milliseconds. */
export const DEFAULT_TIMEOUT_MS = 10 * 60 * 1000;

const LAUNCHER_FOLDER = /(^|\/)node_bin$/;
const LAUNCHER_VARIABLE = /^JS_BINARY__/;

/** A PATH without the folders in which rules_js puts its `node` launcher. */
export function cleanPath(path: string | undefined): string {
    return (path ?? "")
        .split(delimiter)
        .filter((folder) => folder !== "" && !LAUNCHER_FOLDER.test(folder))
        .join(delimiter);
}

/** The environment a child gets: the one given (or this process's) without the launcher's variables and with a clean PATH. */
export function cleanEnvironment(
    given: NodeJS.ProcessEnv | undefined,
): NodeJS.ProcessEnv {
    // A copy, not an empty object: the generated types of a Worker declare some variables required on ProcessEnv.
    const env: NodeJS.ProcessEnv = { ...(given ?? process.env) };
    for (const name of Object.keys(env))
        if (LAUNCHER_VARIABLE.test(name)) delete env[name];
    env["PATH"] = cleanPath(env["PATH"]);
    return env;
}

const found = new Map<string, string>();

/** The binary of the Node that runs: under Bazel the patches of rules_js make `process.execPath` the launcher script, which needs the variables a child does not get. */
export function realNode(): string {
    try {
        return realpathSync("/proc/self/exe");
    } catch {
        return process.execPath;
    }
}

/** The absolute path of a program: Node is this process's own binary (named, or given as `process.execPath`), a path stays, a name is looked for on the clean PATH once per PATH. */
export function resolveProgram(program: string, path: string): string {
    if (program === "node" || program === process.execPath) return realNode();
    if (isAbsolute(program) || program.includes("/")) return program;
    const key = `${path}\0${program}`;
    const known = found.get(key);
    if (known !== undefined) return known;
    for (const folder of path.split(delimiter)) {
        const candidate = join(folder, program);
        try {
            accessSync(candidate, constants.X_OK);
            found.set(key, candidate);
            return candidate;
        } catch {
            continue;
        }
    }
    return program;
}

interface Hardened<O> {
    readonly program: string;
    readonly options: O;
}

function harden<O extends child.SpawnOptions>(
    program: string,
    options: O | undefined,
): Hardened<O> {
    const env = cleanEnvironment(options?.env);
    const hardened = {
        ...options,
        env,
        killSignal: options?.killSignal ?? "SIGKILL",
        ...(options?.timeout === undefined && options?.detached !== true
            ? { timeout: DEFAULT_TIMEOUT_MS }
            : {}),
    } as unknown as O;
    return {
        program: resolveProgram(program, env["PATH"] ?? ""),
        options: hardened,
    };
}

type Spawn = typeof child.spawnSync;
type ExecFile = typeof child.execFileSync;
type Start = typeof child.spawn;

/** Runs a program to its end and returns what it wrote; the same as `spawnSync`, under the rules above. */
export const spawnSync = ((
    program: string,
    args?: unknown,
    options?: unknown,
) => {
    const [list, given] = Array.isArray(args)
        ? [args as string[], options]
        : [[], args];
    const hardened = harden(
        program,
        given as child.SpawnSyncOptions | undefined,
    );
    return child.spawnSync(hardened.program, list, hardened.options);
}) as Spawn;

/** Runs a program and returns its output, failing when it fails; the same as `execFileSync`, under the rules above. */
export const execFileSync = ((
    program: string,
    args?: unknown,
    options?: unknown,
) => {
    const [list, given] = Array.isArray(args)
        ? [args as string[], options]
        : [[], args];
    const hardened = harden(
        program,
        given as child.ExecFileSyncOptions | undefined,
    );
    return child.execFileSync(hardened.program, list, hardened.options);
}) as ExecFile;

let running = 0;

/** Starts a program and returns at once; the same as `spawn`, under the rules above, and refused beyond MAX_CHILDREN at once. */
export const spawn = ((program: string, args?: unknown, options?: unknown) => {
    if (running >= MAX_CHILDREN)
        throw new Error(
            `${program}: ${String(MAX_CHILDREN)} children already run at once; wait for one to end`,
        );
    const [list, given] = Array.isArray(args)
        ? [args as string[], options]
        : [[], args];
    const hardened = harden(program, given as child.SpawnOptions | undefined);
    const started = child.spawn(hardened.program, list, hardened.options);
    running += 1;
    let counted = true;
    const done = (): void => {
        if (counted) running -= 1;
        counted = false;
    };
    started.once("exit", done);
    started.once("error", done);
    return started;
}) as Start;

/** The result of `run`. */
export interface RunResult {
    readonly status: number | null;
    readonly stdout: string;
    readonly stderr: string;
    readonly error?: Error;
}

/** Runs `program` with `args` and returns its status and both streams as text (empty for a stream given to the parent with `stdio`): the front door for a tool that only wants to know what a program said. */
export function run(
    program: string,
    args: readonly string[] = [],
    options: Omit<child.SpawnSyncOptionsWithStringEncoding, "encoding"> = {},
): RunResult {
    const result = spawnSync(program, [...args], {
        ...options,
        encoding: "utf8",
    });
    return {
        status: result.status,
        stdout: result.stdout ?? "",
        stderr: result.stderr ?? "",
        ...(result.error === undefined ? {} : { error: result.error }),
    };
}

/** `execFile` (with a callback) is not offered: start the program with `spawn`, or run it with `spawnSync`. */

/** The port: what orchestration code in TypeScript asks of the machine. Code that has logic around a command (a condition, a loop, a retry) takes a `RunsACommand`; the tests give it a fake. */
export interface RunsACommand {
    run(
        program: string,
        args?: readonly string[],
        options?: Omit<child.SpawnSyncOptionsWithStringEncoding, "encoding">,
    ): RunResult;
}

/** The one adapter of the port: absolute paths, a clean environment, a timeout and a cap on the children, as above. */
export const commandRunner: RunsACommand = { run };

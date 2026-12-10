// Running a program with this terminal as its own, for the tasks a person watches: the arguments one by one, never a shell.
import { commandRunner } from "../../../shared/core/src/process.ts";

import type { Context } from "./pipeline/context.ts";
import { environmentOf } from "./pipeline/context.ts";

/** What runs a program with this terminal as its own: a test hands a fake. */
export type Runner = (
    context: Context,
    program: string,
    args: readonly string[],
    options?: { cwd?: string; env?: Readonly<Record<string, string>> },
) => number;

/** Runs `program` with the output and the input of this process; returns its exit code. */
export function inherit(
    context: Context,
    program: string,
    args: readonly string[],
    options: { cwd?: string; env?: Readonly<Record<string, string>> } = {},
): number {
    const result = commandRunner.run(program, [...args], {
        stdio: "inherit",
        cwd: options.cwd ?? context.cwd,
        env: environmentOf(context, options.env),
    });
    if (result.error !== undefined) {
        context.err(`${program} could not start: ${result.error.message}`);
        return 127;
    }
    return result.status ?? 1;
}

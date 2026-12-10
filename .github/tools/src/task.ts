// Running a task of mise whose name and arguments come from the inputs of a workflow (the `check.yml`
// of every folder), and handing the lines it prints, as `name=value`, to the outputs of the step.
import { spawnSync } from "../../../shared/core/src/process.ts";

import { InputError } from "./standalone.ts";

import { writeOutputs } from "./output.ts";

/** The arguments of a task, separated by white space (the way a shell splits an unquoted word list). */
export function splitArguments(text: string): string[] {
    return text.split(/\s+/).filter((word) => word !== "");
}

export function parseBoolean(
    field: string,
    value: string | undefined,
): boolean {
    if (value === "true") return true;
    if (value === undefined || value === "" || value === "false") return false;
    throw new InputError(
        field,
        `must be "true" or "false", not ${JSON.stringify(value)}`,
    );
}

/** The program and the arguments that run the task. */
export function taskCommand(
    task: string,
    argumentsText: string,
): { program: string; args: string[] } {
    if (!/^(\/\/[a-z./-]*:)?[a-z][a-z0-9:_-]*$/.test(task)) {
        throw new InputError(
            "TASK",
            `${JSON.stringify(task)} is not the name of a task`,
        );
    }
    return {
        program: "mise",
        args: ["run", task, ...splitArguments(argumentsText)],
    };
}

export interface TaskResult {
    readonly status: number;
    readonly stdout: string;
}

/** Runs the task; with `capture`, its standard output is kept (and shown) so the caller can pass it on. */
export function runTask(
    command: { program: string; args: string[] },
    capture: boolean,
): TaskResult {
    const result = spawnSync(command.program, command.args, {
        stdio: ["inherit", capture ? "pipe" : "inherit", "inherit"],
        encoding: "utf8",
        maxBuffer: 256 * 1024 * 1024,
    });
    if (result.error !== undefined) {
        throw new Error(
            `${command.program} could not start: ${result.error.message}`,
        );
    }
    if (capture) process.stdout.write(result.stdout);
    return { status: result.status ?? 1, stdout: capture ? result.stdout : "" };
}

/** What the step does: runs the task from the variables the workflow sets, and passes its lines on when asked. */
export function runFromEnvironment(env: NodeJS.ProcessEnv): number {
    const command = taskCommand(env["TASK"] ?? "", env["ARGUMENTS"] ?? "");
    const capture = parseBoolean("WRITE_OUTPUT", env["WRITE_OUTPUT"]);
    const result = runTask(command, capture);
    if (capture && result.status === 0) writeOutputs(result.stdout);
    return result.status;
}

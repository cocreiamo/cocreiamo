// The fake of the port `RunsACommand`: it answers from a table and records what was asked, so a test of
// orchestration starts no program.
import type { RunResult, RunsACommand } from "../src/process.ts";

export interface FakeRunner extends RunsACommand {
    readonly calls: string[];
}

/** `answers` maps a command line (program and arguments joined by a space) to its result; a command not listed ends 127. */
export function fakeRunner(
    answers: Record<string, Partial<RunResult>>,
): FakeRunner {
    const calls: string[] = [];
    return {
        calls,
        run(program, args = []) {
            const line = [program, ...args].join(" ");
            calls.push(line);
            const answer = answers[line];
            return answer === undefined
                ? { status: 127, stdout: "", stderr: `${program}: not found\n` }
                : { status: 0, stdout: "", stderr: "", ...answer };
        },
    };
}

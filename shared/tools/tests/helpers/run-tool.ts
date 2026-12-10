// Runs a tool of the machine for a test that reads the whole tree: the verdict is the exit status and
// the machine-readable output, never the text a person reads.
import { spawnSync } from "../../../core/src/process.ts";

export interface ToolResult {
    readonly status: number;
    readonly stdout: string;
    readonly stderr: string;
}

export function runTool(
    program: string,
    args: readonly string[],
    cwd: string,
    input?: string,
): ToolResult {
    const result = spawnSync(program, [...args], {
        cwd,
        encoding: "utf8",
        maxBuffer: 256 * 1024 * 1024,
        ...(input === undefined ? {} : { input }),
    });
    if (result.error !== undefined)
        throw new Error(`${program} could not start: ${result.error.message}`);
    return {
        status: result.status ?? 1,
        stdout: result.stdout,
        stderr: result.stderr,
    };
}

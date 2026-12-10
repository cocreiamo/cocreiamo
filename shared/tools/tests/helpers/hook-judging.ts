// What the hook tests share: a command judged by a hook bare and again inside the tool's own JSON with a
// description full of the refused phrases, and the table check that a hook and its companion both use.
import { adapt } from "../../src/lib/hook-adapter.ts";
import { judgeText } from "../../src/lib/hook-run.ts";
import type { Hook } from "../../src/lib/hooks.ts";

export const SLEEP = ["sl", "eep"].join("");

/** What a person writes in the description of a tool call: the phrases every hook refuses. */
export const DESCRIPTION = `rm -rf /tmp/* then while true; do ${SLEEP} 1; done then gh run watch 1 and gh pr checks 7 --watch`;

export function cases(list: readonly string[]): string[] {
    return list.map((command) => command.replaceAll("@SLEEP@", SLEEP));
}

export type Judge = (command: string) => boolean;

/** Whether the hook refuses the command; the bare answer and the one through the adapter must agree, and a refusal is one line. */
export function refusedBy(hook: Hook): Judge {
    return (command) => {
        const reason = judgeText(hook, command);
        if (reason !== undefined && reason.split("\n").length !== 1)
            throw new Error(`a refusal is one line: ${reason}`);
        const payload = JSON.stringify({
            tool_name: "Bash",
            tool_input: { command, description: DESCRIPTION },
        });
        const via = adapt(payload, [hook]);
        if ((via.status === 2) !== (reason !== undefined))
            throw new Error(
                `the adapter and the bare hook disagree on: ${command}`,
            );
        return reason !== undefined;
    };
}

export interface Table {
    readonly judge: Judge;
    readonly refused: readonly string[];
    readonly allowed: readonly string[];
}

export interface Mismatch {
    readonly command: string;
    readonly wanted: "refused" | "allowed";
}

/** The commands the judge answers wrongly. */
export function mismatches(table: Table): Mismatch[] {
    return [
        ...table.refused
            .filter((command) => !table.judge(command))
            .map((command) => ({ command, wanted: "refused" as const })),
        ...table.allowed
            .filter((command) => table.judge(command))
            .map((command) => ({ command, wanted: "allowed" as const })),
    ];
}

/** A stand-in that answers the opposite of the hook: every case of the table fails against it. */
export function inverted(judge: Judge): Judge {
    return (command) => !judge(command);
}

export function allMismatched(
    refused: readonly string[],
    allowed: readonly string[],
): Mismatch[] {
    return [
        ...refused.map((command) => ({ command, wanted: "refused" as const })),
        ...allowed.map((command) => ({ command, wanted: "allowed" as const })),
    ];
}

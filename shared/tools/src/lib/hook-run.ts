// What a hook binary does: reads the command on standard input, judges it, refuses with exit 2 and one line.
import { readFileSync } from "node:fs";

import { main } from "../../../core/src/command.ts";
import type { Hook } from "./hooks.ts";
import { parseCommands, Refusal, type Command } from "./shell-commands.ts";

/** The reason a hook refuses a command line, or undefined to allow. An empty command is allowed without parsing. */
export function judgeText(
    hook: Hook,
    text: string,
    parse: (text: string) => Command[] = parseCommands,
): string | undefined {
    if (text.trim() === "") return undefined;
    try {
        return hook.judge(parse(text));
    } catch (error) {
        if (error instanceof Refusal) return error.message;
        throw error;
    }
}

export async function runHook(hook: Hook): Promise<void> {
    await main(() => {
        const reason = judgeText(hook, readFileSync(0, "utf8"));
        if (reason !== undefined) {
            console.error(reason);
            process.exitCode = 2;
        }
    });
}

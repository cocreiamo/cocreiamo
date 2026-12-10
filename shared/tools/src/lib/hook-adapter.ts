// The adapter of Claude Code's PreToolUse hook on Bash to the neutral hooks: it only translates. It takes
// tool_input.command (never the description), reads it once and gives the commands to every hook in order.
// The first refusal ends it. An input that is not the JSON object the tool sends is refused too: the
// tool's format has changed, and a protection that vanishes silently is worse than a command that stops.
import { HOOKS, type Hook } from "./hooks.ts";
import { parseCommands, Refusal, type Command } from "./shell-commands.ts";

export interface Verdict {
    readonly status: 0 | 2;
    /** The one line for the error output, when refused. */
    readonly message: string;
}

const ALLOWED: Verdict = { status: 0, message: "" };

function refused(message: string): Verdict {
    return { status: 2, message };
}

export function adapt(
    input: string,
    hooks: readonly Hook[] = HOOKS,
    parse: (text: string) => Command[] = parseCommands,
): Verdict {
    let payload: unknown;
    try {
        payload = JSON.parse(input);
    } catch {
        payload = undefined;
    }
    if (
        typeof payload !== "object" ||
        payload === null ||
        Array.isArray(payload)
    )
        return refused(
            "command adapter: the input is not the JSON object the tool sends, so no command is checked; the tool's format may have changed.",
        );
    const unreadable = refused(
        "command adapter: the command could not be read from the input, so no command is checked.",
    );
    const toolInput: unknown = (payload as Record<string, unknown>)[
        "tool_input"
    ];
    if (toolInput === undefined || toolInput === null) return ALLOWED;
    if (typeof toolInput !== "object" || Array.isArray(toolInput))
        return unreadable;
    const command: unknown = (toolInput as Record<string, unknown>)["command"];
    if (
        command === undefined ||
        command === null ||
        command === false ||
        command === ""
    )
        return ALLOWED;
    if (typeof command !== "string") return unreadable;
    let commands: Command[];
    try {
        commands = parse(command);
    } catch (error) {
        if (error instanceof Refusal)
            return refused(`command adapter: ${error.message}`);
        return unreadable;
    }
    for (const hook of hooks) {
        try {
            const reason = hook.judge(commands);
            if (reason !== undefined)
                return refused(`Blocked by ${hook.name}: ${reason}`);
        } catch (error) {
            const why = error instanceof Error ? error.message : String(error);
            return refused(
                `Blocked by ${hook.name}: the hook failed (${why}), so it checked nothing`,
            );
        }
    }
    return ALLOWED;
}

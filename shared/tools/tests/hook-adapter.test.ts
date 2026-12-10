import { describe, expect, test } from "vitest";

import { fitness } from "../../core/src/testing.ts";
import { adapt, type Verdict } from "../src/lib/hook-adapter.ts";
import type { Hook } from "../src/lib/hooks.ts";
import type { Command } from "../src/lib/shell-commands.ts";

// The adapter only translates: the stand-in parser hands every hook the one word of the command text, so the
// stand-in hooks judge the text the adapter extracted and nothing else.
const parse = (text: string): Command[] => [{ words: [text], inLoop: false }];
const text = (commands: readonly Command[]): string =>
    commands.map((c) => c.words.join(" ")).join(" ");

const refusing: Hook = {
    name: "a-refuses",
    judge: (commands) =>
        text(commands).includes("forbidden") ? "no: forbidden" : undefined,
};
const breaking: Hook = {
    name: "b-breaks",
    judge: (commands) => {
        if (text(commands).includes("broken")) throw new Error("exit 1");
        return undefined;
    },
};

const payload = (command: string, description = "harmless") => ({
    tool_name: "Bash",
    tool_input: { command, description },
});
const run = (
    input: unknown,
    hooks: readonly Hook[] = [refusing, breaking],
): Verdict =>
    adapt(
        typeof input === "string" ? input : JSON.stringify(input),
        hooks,
        parse,
    );

function behaviour(hooks: readonly Hook[]): string[] {
    const faults: string[] = [];
    if (run(payload("echo fine"), hooks).status !== 0)
        faults.push("a harmless command is blocked");
    if (run(payload("echo fine", "forbidden broken"), hooks).status !== 0)
        faults.push("the description is judged");
    const blocked = run(payload("run forbidden"), hooks);
    if (
        blocked.status !== 2 ||
        !blocked.message.includes("a-refuses") ||
        !blocked.message.includes("no: forbidden")
    )
        faults.push("a refusal is not named");
    const broken = run(payload("run broken"), hooks);
    if (broken.status !== 2 || !broken.message.includes("failed"))
        faults.push("a failing hook is let through");
    for (const notTheObject of ["not json", "[]", '"text"', "", "null"]) {
        const refusal = run(notTheObject, hooks);
        if (refusal.status !== 2 || refusal.message.split("\n").length !== 1)
            faults.push(`${notTheObject} is not refused`);
    }
    for (const noCommand of [
        { tool_input: {} },
        {},
        { tool_input: { command: "" } },
    ])
        if (run(noCommand, hooks).status !== 0)
            faults.push("an object without a command is blocked");
    return faults;
}

fitness("agentAdapterOnlyTranslates", {
    check: behaviour,
    conforming: [refusing, breaking],
    violating: {
        input: [],
        violations: ["a refusal is not named", "a failing hook is let through"],
    },
});

describe("the adapter", () => {
    test("an unreadable command never passes", () => {
        expect(run({ tool_input: { command: 5 } }).status).toBe(2);
        expect(run({ tool_input: "x" }).status).toBe(2);
    });

    test("a command that cannot be parsed is refused", () => {
        const verdict = adapt(JSON.stringify(payload("echo 'x")), [], () => {
            throw new Error("boom");
        });
        expect(verdict.status).toBe(2);
    });
});

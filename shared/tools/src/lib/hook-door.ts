// The session hook of the one-way doors (skills/crossing-a-one-way-door; requirement
// doorCommandIsRefusedWithoutSessionDecision): a command that a door of standards/one-way-doors.toml
// recognises is refused unless a decision of the founder lists `<door id>:session` in `authorises`. The same
// patterns as the check of the workflows and tasks (standards.ts) read the command, so the two cannot drift;
// a command is read from its parsed words, and a program that only carries text (a commit message, an echo,
// a search) is never a door.
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { frontMatter, type Fields } from "./front-matter.ts";
import type { Hook } from "./hooks.ts";
import { programOf, type Command } from "./shell-commands.ts";
import {
    authorisedDoors,
    doorMatches,
    readDoors,
    type Door,
} from "./standards.ts";

const ROOT = join(import.meta.dirname, "../../../..");
const CARRIES_TEXT = new Set([
    "echo",
    "printf",
    "cat",
    "grep",
    "rg",
    "sed",
    "awk",
    "jq",
    "head",
    "tail",
    "diff",
    "tee",
    "test",
]);
const GIT_TEXT = new Set([
    "commit",
    "tag",
    "notes",
    "log",
    "show",
    "grep",
    "merge",
]);

function quoted(word: string): string {
    return /^[\w@%+=:,./-]+$/.test(word)
        ? word
        : `'${word.replaceAll("'", "'\\''")}'`;
}

/** The doors a command opens, by id. */
export function doorsOf(doors: readonly Door[], command: Command): string[] {
    const [first, second] = command.words;
    const program = programOf(first);
    if (CARRIES_TEXT.has(program)) return [];
    if (program === "git" && GIT_TEXT.has(second ?? "")) return [];
    // A pull request or an issue carries text (a title, a body) and is never a door by itself.
    if (program === "gh" && (second === "pr" || second === "issue")) return [];
    const line = command.words.map(quoted).join(" ");
    return doorMatches(doors, new Map([["session", line]])).map((m) => m.door);
}

export function doorHook(
    doors: () => readonly Door[],
    decisions: () => Iterable<Fields | null>,
): Hook {
    return {
        name: "refuse-door-without-decision",
        judge(commands) {
            const list = doors();
            let authorised: Set<string> | undefined;
            for (const command of commands) {
                for (const id of doorsOf(list, command)) {
                    authorised ??= authorisedDoors(decisions());
                    if (authorised.has(`${id}:session`)) continue;
                    const door = list.find((d) => d.id === id);
                    return `the one-way door ${id} (${door?.kind ?? ""}) has no decision of the founder with authorises ${id}:session: stop, write the request in the chat; instead: ${door?.instead ?? "ask"}.`;
                }
            }
            return undefined;
        },
    };
}

function readDecisions(root: string): Fields[] {
    const directory = join(root, "architecture/decisions");
    if (!existsSync(directory)) return [];
    return readdirSync(directory)
        .filter((name) => name.endsWith(".md"))
        .flatMap((name) => {
            const fields = frontMatter(
                readFileSync(join(directory, name), "utf8"),
            );
            return fields === null ? [] : [fields];
        });
}

export function doorHookOf(root: string = ROOT): Hook {
    const file = join(root, "shared/standards/one-way-doors.toml");
    return doorHook(
        () => readDoors(file, readFileSync(file, "utf8")),
        () => readDecisions(root),
    );
}

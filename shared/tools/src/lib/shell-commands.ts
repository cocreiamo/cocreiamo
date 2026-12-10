// The simple commands of a shell command line, read from the syntax tree of the adopted shell parser
// (`shfmt --to-json`, pinned in shared/mise.toml). A hook judges these commands, never the raw text: a
// phrase inside a commit message, a search pattern, a here-document or a comment is data. The walk finds the
// commands in every branch, block, subshell, function body and command substitution, and knows exactly which
// are inside a for, while or until loop (the condition and the body, never what follows). The script of
// `bash -c` and the words of `eval` are read the same way, and so is the command after a wrapper (`sudo`,
// `env`, `timeout`, `xargs`, `watch`...). What it does not see is listed in shared/hooks/README.md.
// Every failure of the parser or of the walk is a Refusal: a command that could not be read is never let
// through.
import { commandRunner } from "../../../core/src/process.ts";
import { accessSync, constants, realpathSync } from "node:fs";
import { basename, delimiter, join } from "node:path";

/** A command that no hook can judge, or that a hook refuses: the message is the one line shown to the agent. */
export class Refusal extends Error {
    constructor(message: string) {
        super(message);
        this.name = "Refusal";
    }
}

/** One simple command, after its wrappers: the words as the shell passes them (quotes removed). */
export interface Command {
    readonly words: readonly string[];
    /** True when the command is in the condition or the body of a loop (or runs under `watch`). */
    readonly inLoop: boolean;
}

/** The parser: the text of a command line in, the JSON text of its syntax tree out. */
export type Shfmt = (text: string) => string;

// ---- the syntax tree of shfmt, typed ----------------------------------------------

export type Json =
    | null
    | boolean
    | number
    | string
    | readonly Json[]
    | { readonly [key: string]: Json };

type JsonObject = { readonly [key: string]: Json };

function isObject(value: Json | undefined): value is JsonObject {
    return typeof value === "object" && value !== null && !Array.isArray(value);
}

function isArray(value: Json | undefined): value is readonly Json[] {
    return Array.isArray(value);
}

/** A piece of a word, reduced to what a hook needs to know about it. */
export type WordPart =
    | { readonly kind: "literal"; readonly value: string }
    | { readonly kind: "single-quoted"; readonly value: string }
    | { readonly kind: "double-quoted"; readonly parts: readonly WordPart[] }
    | {
          readonly kind: "parameter";
          readonly short: boolean;
          readonly name: string;
      }
    | { readonly kind: "substitution" }
    | { readonly kind: "other" };

export type Word = readonly WordPart[];

function stringField(node: JsonObject, name: string): string {
    const value = node[name];
    return typeof value === "string" ? value : "";
}

function readParts(value: Json | undefined): WordPart[] {
    if (value === undefined || value === null) return [];
    if (!isArray(value))
        throw new Refusal(
            "the syntax tree of the command has an unexpected shape, so no hook can read it.",
        );
    return value.map(readPart);
}

function readPart(value: Json): WordPart {
    if (!isObject(value))
        throw new Refusal(
            "the syntax tree of the command has an unexpected shape, so no hook can read it.",
        );
    switch (value["Type"]) {
        case "Lit":
            return { kind: "literal", value: stringField(value, "Value") };
        case "SglQuoted":
            return {
                kind: "single-quoted",
                value: stringField(value, "Value"),
            };
        case "DblQuoted":
            return { kind: "double-quoted", parts: readParts(value["Parts"]) };
        case "ParamExp": {
            const param = value["Param"];
            return {
                kind: "parameter",
                short: value["Short"] === true,
                name: isObject(param) ? stringField(param, "Value") : "",
            };
        }
        case "CmdSubst":
            return { kind: "substitution" };
        default:
            return { kind: "other" };
    }
}

function readWord(value: Json | undefined): Word {
    if (!isObject(value))
        throw new Refusal(
            "the syntax tree of the command has an unexpected shape, so no hook can read it.",
        );
    return readParts(value["Parts"]);
}

/**
 * The text of a part with the quotes removed: a backslash outside quotes escapes the next character
 * (`\rm` is `rm`), inside double quotes it escapes only `$`, a backtick, `"` and `\`. A variable is written
 * `$NAME` or `${NAME}`; any other part that is not literal is empty.
 */
function partText(part: WordPart, doubleQuoted: boolean): string {
    switch (part.kind) {
        case "literal":
            return doubleQuoted
                ? part.value.replace(/\\([$`"\\])/g, "$1")
                : part.value.replace(/\\(.)/g, "$1");
        case "single-quoted":
            return part.value;
        case "double-quoted":
            return part.parts.map((inner) => partText(inner, true)).join("");
        case "parameter":
            return part.short ? `$${part.name}` : `\${${part.name}}`;
        case "substitution":
            return "$()";
        case "other":
            return "";
    }
}

export function wordText(word: Word): string {
    return word.map((part) => partText(part, false)).join("");
}

function assignedName(node: JsonObject): string {
    const name = node["Name"];
    return isObject(name) ? stringField(name, "Value") : "";
}

function isAssignment(node: JsonObject): boolean {
    return (
        node["Type"] === undefined &&
        isObject(node["Name"]) &&
        isObject(node["Value"]) &&
        assignedName(node) !== ""
    );
}

interface Found {
    readonly inLoop: boolean;
    readonly words: readonly string[];
    readonly stdin: string;
}

/** What a statement gives its command on standard input as text: a here-document or a here-string. */
function stdinText(statement: JsonObject): string {
    const redirects = statement["Redirs"];
    if (!isArray(redirects)) return "";
    const documents: string[] = [];
    const strings: string[] = [];
    for (const redirect of redirects) {
        if (!isObject(redirect)) continue;
        const op = redirect["Op"];
        if (op === "<<" || op === "<<-") {
            const body = redirect["Hdoc"];
            if (body !== undefined && body !== null)
                documents.push(wordText(readWord(body)));
        } else if (op === "<<<") {
            strings.push(wordText(readWord(redirect["Word"])));
        }
    }
    return [...documents, ...strings].join("\n");
}

/**
 * Every simple command of a tree, in order. `inLoop` is true for a command inside the condition or the body
 * of a for, while or until loop, and only there.
 */
function walkCommands(
    node: Json | undefined,
    inLoop: boolean,
    found: Found[],
): void {
    if (isArray(node)) {
        for (const item of node) walkCommands(item, inLoop, found);
        return;
    }
    if (!isObject(node)) return;
    const command = node["Cmd"];
    if (isObject(command) && command["Type"] === "CallExpr") {
        const args = command["Args"];
        if (isArray(args) && args.length > 0) {
            found.push({
                inLoop,
                words: args.map((arg) => wordText(readWord(arg))),
                stdin: stdinText(node),
            });
        }
        // A redirection that writes is seen as a command of two words, the operator and the target, so that
        // a hook can judge where a command writes.
        const redirects = node["Redirs"];
        if (isArray(redirects))
            for (const redirect of redirects) {
                if (!isObject(redirect)) continue;
                const op = redirect["Op"];
                if (
                    typeof op === "string" &&
                    [">", ">>", ">|", "&>", "&>>"].includes(op) &&
                    isObject(redirect["Word"])
                )
                    found.push({
                        inLoop,
                        words: [op, wordText(readWord(redirect["Word"]))],
                        stdin: "",
                    });
            }
        walkCommands(command["Args"], inLoop, found);
        walkCommands(command["Assigns"], inLoop, found);
        walkCommands(node["Redirs"], inLoop, found);
    } else if (isAssignment(node)) {
        // A variable assigned before a command, or by export or declare: seen as a command of one word,
        // `NAME=value`, so that a hook can judge what a command is run with (LEFTHOOK=0).
        const value = node["Value"];
        const text = isObject(value) ? wordText(readWord(value)) : "";
        found.push({
            inLoop,
            words: [`${assignedName(node)}=${text}`],
            stdin: "",
        });
        walkCommands(value, inLoop, found);
    } else if (node["Type"] === "ForClause") {
        walkCommands(node["Loop"], inLoop, found);
        walkCommands(node["Do"], true, found);
    } else if (node["Type"] === "WhileClause") {
        walkCommands(node["Cond"], true, found);
        walkCommands(node["Do"], true, found);
    } else {
        for (const value of Object.values(node))
            walkCommands(value, inLoop, found);
    }
}

/** The commands of the JSON text of a syntax tree (what `shfmt --to-json` prints). */
export function commandsOfTree(treeText: string): Found[] {
    if (treeText.trim() === "")
        throw new Refusal(
            "the shell parser gave nothing for the command, so no hook can read it.",
        );
    let tree: Json;
    try {
        // JSON.parse returns exactly a Json value.
        tree = JSON.parse(treeText) as Json;
    } catch (error) {
        throw new Refusal(
            `the syntax tree of the command is not JSON, so no hook can read it: ${(error as Error).message}`,
        );
    }
    if (!isObject(tree))
        throw new Refusal(
            "the syntax tree of the command has an unexpected shape, so no hook can read it.",
        );
    const found: Found[] = [];
    walkCommands(tree["Stmts"], false, found);
    return found;
}

// ---- the wrappers that run another command ---------------------------------------

const LIMIT_OF_NESTING = 5;

/** The last component of a path: `/usr/bin/rm` is `rm`. */
export function programOf(word: string | undefined): string {
    return word === undefined ? "" : word.slice(word.lastIndexOf("/") + 1);
}

/** Removes the leading options of `words`; an option named in `valued` takes the next word as its value. */
function dropOptions(
    words: readonly string[],
    valued: readonly string[],
): string[] {
    let rest = [...words];
    while (rest.length > 0) {
        const word = rest[0] ?? "";
        if (word === "--") {
            rest = rest.slice(1);
            break;
        }
        if (!word.startsWith("-")) break;
        rest = rest.slice(valued.includes(word) ? 2 : 1);
    }
    return rest;
}

const SUDO_VALUED = [
    "-u",
    "-g",
    "-h",
    "-p",
    "-C",
    "-D",
    "-R",
    "-T",
    "-U",
    "--user",
    "--group",
    "--host",
    "--prompt",
    "--chdir",
    "--role",
    "--type",
    "--other-user",
    "--close-from",
];
const XARGS_VALUED = [
    "-n",
    "-P",
    "-d",
    "-L",
    "-s",
    "-E",
    "-a",
    "-I",
    "--max-args",
    "--max-procs",
    "--delimiter",
    "--max-lines",
    "--max-chars",
    "--eof",
    "--arg-file",
    "--process-slot-var",
];

interface Stripped {
    readonly words: readonly string[];
    /** The string of `env -S`: a command line of its own, read by the caller. */
    readonly envSplit: string;
    /** True after `watch`, which runs its command again and again. */
    readonly wrappedLoop: boolean;
}

/** The command a wrapper runs, with the wrapper and its options removed. */
export function stripWrappers(input: readonly string[]): Stripped {
    let words = [...input];
    let wrappedLoop = false;
    while (words.length > 0) {
        const rest = words.slice(1);
        switch (programOf(words[0])) {
            case "sudo":
            case "doas":
                words = dropOptions(rest, SUDO_VALUED);
                break;
            case "env": {
                words = rest;
                let envSplit = "";
                while (words.length > 0) {
                    const word = words[0] ?? "";
                    if (word === "-S" || word === "--split-string") {
                        envSplit = words[1] ?? "";
                        words = words.slice(2);
                    } else if (
                        word.startsWith("--split-string=") ||
                        /^-S./.test(word)
                    ) {
                        envSplit = word.slice(word.search(/[=S]/) + 1);
                        words = words.slice(1);
                    } else if (
                        ["-u", "-C", "--unset", "--chdir"].includes(word)
                    ) {
                        words = words.slice(2);
                    } else if (word.startsWith("-") || word.includes("=")) {
                        words = words.slice(1);
                    } else {
                        break;
                    }
                }
                if (envSplit !== "")
                    return { words: [], envSplit, wrappedLoop };
                break;
            }
            case "nohup":
            case "command":
            case "exec":
            case "setsid":
            case "builtin":
            case "stdbuf":
                words = dropOptions(rest, ["-i", "-o", "-e"]);
                break;
            case "nice":
                words = dropOptions(rest, ["-n"]);
                break;
            case "ionice":
                words = dropOptions(rest, ["-c", "-n", "-p", "-P", "-u"]);
                break;
            case "timeout":
                words = dropOptions(rest, [
                    "-s",
                    "-k",
                    "--signal",
                    "--kill-after",
                ]).slice(1);
                break;
            case "watch":
                words = dropOptions(rest, ["-n", "--interval"]);
                wrappedLoop = true;
                break;
            case "xargs":
                words = dropOptions(rest, XARGS_VALUED);
                break;
            default:
                return { words, envSplit: "", wrappedLoop };
        }
    }
    return { words, envSplit: "", wrappedLoop };
}

const SHELLS = ["bash", "sh", "zsh", "dash", "ksh"];

function parseText(
    text: string,
    outer: boolean,
    depth: number,
    shfmt: Shfmt,
    commands: Command[],
): void {
    if (depth > LIMIT_OF_NESTING)
        throw new Refusal(
            "a command nested more than five levels deep in bash -c or eval is not read.",
        );
    for (const found of commandsOfTree(shfmt(text))) {
        const stripped = stripWrappers(found.words);
        const inLoop = outer || found.inLoop || stripped.wrappedLoop;
        // What `env` sets for the command is read as the assignments of a shell are: one word, NAME=value.
        if (programOf(found.words[0]) === "env")
            for (const word of found.words.slice(1))
                if (/^[A-Za-z_]\w*=/.test(word))
                    commands.push({ words: [word], inLoop });
        if (stripped.envSplit !== "") {
            parseText(stripped.envSplit, inLoop, depth + 1, shfmt, commands);
            continue;
        }
        const words = stripped.words;
        if (words.length === 0) continue;
        commands.push({ words, inLoop });
        // watch "gh pr checks 1": the one word is a command line of its own
        const only = words[0] ?? "";
        if (stripped.wrappedLoop && words.length === 1 && only.includes(" "))
            parseText(only, true, depth + 1, shfmt, commands);
        const program = programOf(words[0]);
        if (SHELLS.includes(program)) {
            let foundScript = false;
            for (let i = 1; i < words.length - 1; i++) {
                const word = words[i] ?? "";
                if (word.startsWith("--")) continue;
                if (word === "-o" || word === "-O") {
                    i++;
                    continue;
                }
                if (/^-[\s\S]*c/.test(word)) {
                    parseText(
                        words[i + 1] ?? "",
                        inLoop,
                        depth + 1,
                        shfmt,
                        commands,
                    );
                    foundScript = true;
                    break;
                }
                if (word.startsWith("-")) continue;
                break; // the first word that is not an option: a script file and its arguments
            }
            // a shell given a here-document or a here-string runs it as a script
            if (!foundScript && found.stdin !== "")
                parseText(found.stdin, inLoop, depth + 1, shfmt, commands);
        } else if (program === "eval") {
            parseText(
                words.slice(1).join(" "),
                inLoop,
                depth + 1,
                shfmt,
                commands,
            );
        }
    }
}

/** Every simple command of a command line, in every branch, with the wrappers removed. Throws a Refusal when it cannot be read. */
export function parseCommands(
    text: string,
    shfmt: Shfmt = runShfmt,
): Command[] {
    const commands: Command[] = [];
    parseText(text, false, 0, shfmt, commands);
    return commands;
}

// ---- the parser as a program ------------------------------------------------------

function executable(path: string): boolean {
    try {
        accessSync(path, constants.X_OK);
        return true;
    } catch {
        return false;
    }
}

/** A shim of mise is mise itself, which picks the version from the working directory: outside a repository that pins the tool it has none. */
export function isMiseShim(path: string): boolean {
    try {
        return basename(realpathSync(path)) === "mise";
    } catch {
        return false;
    }
}

/** A pinned tool: on the path, or else the one mise installed for this repository. */
const KNOWN_TOOLS = new Map<string, string>();

export function findTool(
    name: string,
    env: NodeJS.ProcessEnv = process.env,
): string {
    const key = `${name}\0${env["PATH"] ?? ""}`;
    const known = KNOWN_TOOLS.get(key);
    if (known !== undefined) return known;
    const found = locateTool(name, env);
    KNOWN_TOOLS.set(key, found);
    return found;
}

function locateTool(name: string, env: NodeJS.ProcessEnv): string {
    for (const directory of (env["PATH"] ?? "").split(delimiter)) {
        if (directory === "") continue;
        const candidate = join(directory, name);
        if (executable(candidate) && !isMiseShim(candidate)) return candidate;
    }
    const mise = commandRunner.run(
        "mise",
        ["-C", import.meta.dirname, "which", name],
        {},
    );
    const found = mise.status === 0 ? mise.stdout.trim() : "";
    if (found === "")
        throw new Refusal(
            `${name} is not installed, so no command is checked: run mise install in the repository of the hooks.`,
        );
    return found;
}

/** The adopted shell parser: bash syntax, the tree as JSON. A text that is not valid shell is refused. */
export function runShfmt(text: string): string {
    const result = commandRunner.run(
        findTool("shfmt"),
        ["-ln", "bash", "--to-json"],
        {
            input: `${text}\n`,
            maxBuffer: 256 * 1024 * 1024,
        },
    );
    if (result.error !== undefined)
        throw new Refusal(
            `the shell parser could not start, so no command is checked: ${result.error.message}`,
        );
    if (result.status !== 0) {
        const reason = result.stderr.split("\n")[0] ?? "";
        throw new Refusal(
            `the command is not valid shell, so no hook can read it: ${reason}`,
        );
    }
    return result.stdout;
}

// The comments of a repository, checked for what is never a comment: code that was commented out,
// and a to-do that names no task or issue (skills/writing-comments/SKILL.md).
//
// Reads the comments of the files whose type is in SYNTAX and nothing else. A comment that starts a
// line is read in every type; in Python the comments are those a tokenizer finds, so a string that
// holds a hash is not one. Whether a Python comment is code is decided by shape (an assignment, an
// import, a definition, a flow statement or a call), since no Python parser runs here.
import { join } from "node:path";

import {
    baseName,
    readTextOrNull,
    repositoryFiles,
    suffixOf,
} from "./tree-files.ts";

export type Syntax = "hash" | "slash";

/** The comment syntaxes of each file type the repository holds; a type that is not here is not read. TypeScript is read by Oxlint, through the rule of src/oxlint/comments.ts. */
export const SYNTAX: Readonly<Record<string, readonly Syntax[]>> = {
    ".bash": ["hash"],
    ".cs": ["slash"],
    ".container": ["hash"],
    ".image": ["hash"],
    ".java": ["slash"],
    ".js": ["slash"],
    ".mjs": ["slash"],
    ".pod": ["hash"],
    ".py": ["hash"],
    ".sh": ["hash"],
    ".sysml": ["slash"],
    ".tf": ["hash", "slash"],
    ".toml": ["hash"],
    ".yaml": ["hash"],
    ".yml": ["hash"],
};
const BY_NAME: Readonly<Record<string, readonly Syntax[]>> = {
    Containerfile: ["hash"],
};
const MARKER = /\b(TODO|FIXME|XXX|HACK)\b/;
const AN_ID = /#\d+|\b[A-Z][A-Z0-9]+-\d+\b/;
/** What a tool reads from a comment: it is not prose and not code. */
const DIRECTIVE =
    /^(noqa|type:|pragma|fmt:|shellcheck|nosec|pylint:|mypy:|pyright:|MISE\b|USAGE\b|SPDX-|prettier-ignore|taplo|typos|zizmor|-\*-)/;
const SHELL_CODE =
    /(\s(&&|\|\|)\s\S)|(^(if|for|while)\b.*;\s*(then|do)$)|(^(fi|done|esac)$)|(^export \w+=)|(^\w+=\S+$)|(^\$ \S)|(^exit \d+$)/;
const SLASH_CODE =
    /(^[A-Za-z_][\w.]*\s*(\(|=|\.\w)[^;]*;$)|(^\}$)|(^(if|for|while|return|import|class|package|public|private)\b.*[;{]$)|(^(attribute|part|requirement|enum|item|satisfy)\s+[\w:<>'.]+.*[;{]$)/;

export interface CommentFault {
    readonly line: number;
    readonly what: string;
    readonly todo: string;
}

interface Comment {
    readonly line: number;
    readonly text: string;
}

const KEYWORDS = new Set([
    "if",
    "else",
    "and",
    "or",
    "not",
    "in",
    "is",
    "for",
    "lambda",
    "await",
    "None",
    "True",
    "False",
]);

function balanced(text: string): boolean {
    const stack: string[] = [];
    const closes: Record<string, string> = { ")": "(", "]": "[", "}": "{" };
    let quote = "";
    for (const c of text) {
        if (quote !== "") {
            if (c === quote) quote = "";
        } else if (c === '"' || c === "'") quote = c;
        else if ("([{".includes(c)) stack.push(c);
        else if (c in closes) {
            if (stack.pop() !== closes[c]) return false;
        }
    }
    return stack.length === 0 && quote === "";
}

/** Whether a text reads as one Python expression: balanced, and no two names side by side (that is prose) unless one is a keyword. */
function looksLikeExpression(text: string): boolean {
    if (text.trim() === "" || !balanced(text)) return false;
    const plain = text.replace(/"[^"]*"|'[^']*'/g, '""');
    for (const match of plain.matchAll(
        /([A-Za-z_]\w*)[ \t]+(?=([A-Za-z_]\w*))/g,
    )) {
        const left = match[1] ?? "";
        const right = match[2] ?? "";
        if (!KEYWORDS.has(left) && !KEYWORDS.has(right)) return false;
    }
    return true;
}

const DOTTED = String.raw`[A-Za-z_][\w.]*`;
const IMPORT = new RegExp(
    String.raw`^import\s+${DOTTED}(\s+as\s+\w+)?(\s*,\s*${DOTTED}(\s+as\s+\w+)?)*$`,
);
const FROM_IMPORT = new RegExp(
    String.raw`^from\s+\.*${DOTTED}?\s+import\s+(\*|\(?[\w\s,]+\)?)$`,
);
const DEFINITION = /^(async\s+)?def\s+\w+\s*\(.*\)\s*(->\s*[^:]+)?:$/;
const CLASS = /^class\s+\w+\s*(\(.*\))?:$/;
const ASSIGNMENT =
    /^[A-Za-z_][\w.]*(\[[^\]]*\])?(\s*,\s*[A-Za-z_][\w.]*(\[[^\]]*\])?)*\s*(\+|-|\*|\/\/|\/|%|\*\*|\||&|\^|@|<<|>>)?=(?!=)\s*(.+)$/;
const FLOW =
    /^(if|elif|while)\s+(.+):$|^for\s+[\w\s,()]+\s+in\s+(.+):$|^with\s+(.+):$/;
const RETURN = /^(return|raise|assert|del)(\s+(.+))?$/;
const CALL = /^[A-Za-z_][\w.]*\(.*\)$/;

/** Whether a comment is a Python statement: an assignment, an import, a definition, a flow statement or a call. A word, a phrase or a label ('Note: x') is not. */
export function isPythonCode(text: string): boolean {
    const tail = (rest: string | undefined): boolean =>
        rest === undefined || looksLikeExpression(rest);
    if (IMPORT.test(text) || FROM_IMPORT.test(text)) return true;
    if (DEFINITION.test(text) || CLASS.test(text)) return true;
    if (text === "try:" || text === "finally:") return true;
    const assignment = ASSIGNMENT.exec(text);
    if (assignment !== null) return tail(assignment[6]);
    const flow = FLOW.exec(text);
    if (flow !== null) return tail(flow[2] ?? flow[3] ?? flow[4]);
    const keyword = RETURN.exec(text);
    if (keyword !== null) return tail(keyword[3]);
    return CALL.test(text) && looksLikeExpression(text);
}

/** The comments the Python tokenizer finds: a hash outside any string. Null when a string never closes. */
function pythonComments(text: string): Comment[] | null {
    const found: Comment[] = [];
    let line = 1;
    let i = 0;
    while (i < text.length) {
        const c = text.charAt(i);
        if (c === "\n") {
            line++;
            i++;
        } else if (c === "#") {
            let end = text.indexOf("\n", i);
            if (end === -1) end = text.length;
            found.push({
                line,
                text: text.slice(i, end).replace(/^#+/, "").trim(),
            });
            i = end;
        } else if (c === '"' || c === "'") {
            const triple = text.startsWith(c.repeat(3), i);
            const close = triple ? c.repeat(3) : c;
            i += close.length;
            for (;;) {
                if (i >= text.length) return null;
                const d = text.charAt(i);
                if (d === "\\") {
                    if (text.charAt(i + 1) === "\n") line++;
                    i += 2;
                } else if (text.startsWith(close, i)) {
                    i += close.length;
                    break;
                } else if (d === "\n") {
                    if (!triple) return null;
                    line++;
                    i++;
                } else i++;
            }
        } else i++;
    }
    return found;
}

/** The comments of a file, each with its line number and its text without the marker. */
export function comments(
    name: string,
    text: string,
    syntaxes: readonly Syntax[],
): Comment[] {
    if (name.endsWith(".py")) {
        const tokens = pythonComments(text);
        if (tokens !== null) return tokens;
    }
    const found: Comment[] = [];
    let inside = false;
    text.split(/\r?\n/).forEach((raw, index) => {
        const number = index + 1;
        const stripped = raw.trim();
        if (syntaxes.includes("hash") && stripped.startsWith("#")) {
            if (!(number === 1 && stripped.startsWith("#!")))
                found.push({
                    line: number,
                    text: stripped.replace(/^#+/, "").trim(),
                });
        } else if (syntaxes.includes("slash")) {
            if (inside || stripped.startsWith("/*")) {
                const body = stripped.replace(/^\/\*/, "").replace(/\*\/$/, "");
                found.push({
                    line: number,
                    text: body.replace(/^\*+/, "").trim(),
                });
                inside = !stripped.includes("*/");
            } else if (stripped.startsWith("//")) {
                found.push({
                    line: number,
                    text: stripped.replace(/^\/+/, "").trim(),
                });
            }
        }
    });
    return found;
}

/** How a comment is read for code: as Python, as shell, or as a language of the slash family. */
export interface CodeShapes {
    readonly python: boolean;
    readonly shell: boolean;
    readonly slash: boolean;
}

/** The fault of one comment, its text without the marker: a to-do that names no task, or commented-out code. */
export function commentFault(
    comment: string,
    shapes: CodeShapes,
): Omit<CommentFault, "line"> | undefined {
    if (comment === "" || DIRECTIVE.test(comment)) return undefined;
    const shown = JSON.stringify(comment.slice(0, 60));
    if (MARKER.test(comment) && !AN_ID.test(comment))
        return {
            what: `a to-do with no task or issue id: ${shown}`,
            todo: "give it the id of the task or issue that holds it, or delete it",
        };
    const code =
        (shapes.python && isPythonCode(comment)) ||
        (shapes.shell && SHELL_CODE.test(comment)) ||
        (shapes.slash && SLASH_CODE.test(comment));
    return code
        ? {
              what: `commented-out code: ${shown}`,
              todo: "delete it: the history of the repository holds it",
          }
        : undefined;
}

/** The faults of one file: a to-do that names no task, and commented-out code. */
export function commentFaults(
    name: string,
    text: string,
    syntaxes: readonly Syntax[],
): CommentFault[] {
    const suffix = suffixOf(name);
    const shell =
        suffix === ".sh" ||
        suffix === ".bash" ||
        (suffix === "" && !(baseName(name) in BY_NAME));
    const shapes: CodeShapes = {
        python: name.endsWith(".py"),
        shell,
        slash: syntaxes.includes("slash"),
    };
    return comments(name, text, syntaxes).flatMap(({ line, text: comment }) => {
        const fault = commentFault(comment, shapes);
        return fault === undefined ? [] : [{ line, ...fault }];
    });
}

/** The comment syntaxes of a file, from its name, or from its first line when it is a script with no extension; null when it is not read. */
export function syntaxesOf(
    name: string,
    text: string,
): readonly Syntax[] | null {
    const base = baseName(name);
    const byName = BY_NAME[base];
    if (byName !== undefined) return byName;
    const suffix = suffixOf(name);
    const bySuffix = SYNTAX[suffix];
    if (bySuffix !== undefined) return bySuffix;
    if (suffix === "" && text.startsWith("#!")) return ["hash"];
    return null;
}

export interface CommentsReport {
    readonly faults: readonly string[];
    readonly read: number;
}

/** The faults, as sentences, and the number of files read, of a repository; `files` says which. */
export function checkRepository(
    root: string,
    files: readonly string[] = repositoryFiles(root),
): CommentsReport {
    const faults: string[] = [];
    let read = 0;
    for (const relative of files) {
        const text = readTextOrNull(join(root, relative));
        if (text === null) continue;
        const syntaxes = syntaxesOf(relative, text);
        if (syntaxes === null) continue;
        read++;
        for (const fault of commentFaults(relative, text, syntaxes))
            faults.push(
                `${relative}:${String(fault.line)}: ${fault.what}; ${fault.todo}`,
            );
    }
    return { faults, read };
}

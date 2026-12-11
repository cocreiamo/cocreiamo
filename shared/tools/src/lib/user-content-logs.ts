// No log call carries user content (requirement noLogCallCarriesUserContent; principle
// shared/principles/content-ledger-and-logs-are-three-flows.md). A call of a console or logger method is
// read from the source text, its arguments split at the top level, and each argument, each expression
// inside a template literal and each argument of JSON.stringify or String is refused when it names a body,
// form data, a prompt, messages or a whole request or response. A value renamed before the call, or a
// name built in pieces, is out of reach of this reading: it is the reviewer's to refuse.
import type { TextFile } from "./tracked-text.ts";

const CALL =
    /\b(console|logger|log)\s*\.\s*(log|info|warn|error|debug|trace)\s*\(/g;

/** What a log may never take: content of a user, or a whole message that carries it. */
const CONTENT =
    /^(?:[\w$]+(?:\?\.|\.))*(?:request|req|response|res|body|rawBody|formData|form|prompt|prompts|messages)(?:\(\))?$|\.(?:json|text|formData|arrayBuffer|blob)\(\)$/;

/** The text between the parenthesis at `open` and its match, strings and template literals skipped. */
export function argumentsAt(text: string, open: number): string {
    let depth = 0;
    let quote: string | undefined;
    for (let at = open; at < text.length; at++) {
        const char = text[at];
        if (quote !== undefined) {
            if (char === "\\") at++;
            else if (char === quote) quote = undefined;
            continue;
        }
        if (char === '"' || char === "'" || char === "`") quote = char;
        else if (char === "(" || char === "[" || char === "{") depth++;
        else if (char === ")" || char === "]" || char === "}") {
            depth--;
            if (depth === 0) return text.slice(open + 1, at);
        }
    }
    return text.slice(open + 1);
}

/** The arguments of a call, split at the commas of the top level. */
export function splitArguments(text: string): string[] {
    const parts: string[] = [];
    let depth = 0;
    let quote: string | undefined;
    let start = 0;
    for (let at = 0; at < text.length; at++) {
        const char = text[at];
        if (quote !== undefined) {
            if (char === "\\") at++;
            else if (char === quote) quote = undefined;
            continue;
        }
        if (char === '"' || char === "'" || char === "`") quote = char;
        else if (char === "(" || char === "[" || char === "{") depth++;
        else if (char === ")" || char === "]" || char === "}") depth--;
        else if (char === "," && depth === 0) {
            parts.push(text.slice(start, at));
            start = at + 1;
        }
    }
    parts.push(text.slice(start));
    return parts.map((part) => part.trim()).filter((part) => part !== "");
}

/** The expressions an argument hands to the log: itself, what a template interpolates, what is serialised. */
function expressions(argument: string): string[] {
    const found = [argument];
    for (const match of argument.matchAll(/\$\{([^}]*)\}/g))
        found.push(match[1] ?? "");
    for (const match of argument.matchAll(
        /\b(?:JSON\.stringify|String|inspect)\s*\(/g,
    ))
        found.push(
            ...splitArguments(
                argumentsAt(argument, (match.index ?? 0) + match[0].length - 1),
            ).slice(0, 1),
        );
    return found.map((expression) =>
        expression
            .trim()
            .replace(/^await\s+/, "")
            .replace(/\s+as\s+[\w<>[\]|. ]+$/, "")
            .replace(/[!?]+$/, ""),
    );
}

const SOURCE = /\.(?:[cm]?[jt]sx?|py)$/;

function lineOf(text: string, index: number): number {
    return text.slice(0, index).split("\n").length;
}

/** Every log call of a file that takes user content, named by file, line and argument. */
export function userContentFaults(file: TextFile): string[] {
    if (!SOURCE.test(file.name)) return [];
    const faults: string[] = [];
    for (const call of file.text.matchAll(CALL)) {
        const open = (call.index ?? 0) + call[0].length - 1;
        for (const argument of splitArguments(argumentsAt(file.text, open)))
            for (const expression of expressions(argument))
                if (CONTENT.test(expression))
                    faults.push(
                        `${file.name}:${String(lineOf(file.text, call.index ?? 0))}: ${call[1] ?? ""}.${call[2] ?? ""} logs ${expression}; log the error type, the status and the trace id instead`,
                    );
    }
    return faults;
}

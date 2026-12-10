// The thresholds a requirement of the model holds: `attribute <name> : <type> = <literal> [unit];` inside
// the body of the requirement (`requirement <'R15'> coreWithinBudget { ... }`). A test that reads a
// threshold also asserts its unit, as the pilot does not check that the unit fits the quantity.
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { FileError } from "../../../core/src/index.ts";

export interface Threshold {
    readonly value: number;
    /** The unit in brackets (`[SI::s]` is `s`), or null for a count. */
    readonly unit: string | null;
}

function* models(directory: string): Generator<string> {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        const path = join(directory, entry.name);
        if (entry.isDirectory()) yield* models(path);
        else if (entry.name.endsWith(".sysml")) yield path;
    }
}

/** The text between the braces of the requirement with this short name or name, or undefined. */
export function requirementBody(
    text: string,
    requirement: string,
): string | undefined {
    const head = new RegExp(
        `requirement\\s+(?:<'${requirement}'>\\s*\\w+|${requirement})\\s*\\{`,
    ).exec(text);
    if (head === null) return undefined;
    let depth = 1;
    let at = head.index + head[0].length;
    const start = at;
    while (at < text.length && depth > 0) {
        const char = text.charAt(at);
        if (char === "{") depth += 1;
        else if (char === "}") depth -= 1;
        at += 1;
    }
    return text.slice(start, at - 1);
}

/** The threshold `name` of `requirement` in the models under `directory`. */
export function readThreshold(
    directory: string,
    requirement: string,
    name: string,
): Threshold {
    for (const file of models(directory)) {
        const body = requirementBody(readFileSync(file, "utf8"), requirement);
        if (body === undefined) continue;
        const match = new RegExp(
            `attribute\\s+${name}\\s*:[^=;]*=\\s*(\\d+(?:\\.\\d+)?)\\s*(?:\\[\\s*(?:\\w+::)?(\\w+)\\s*\\])?\\s*;`,
        ).exec(body);
        if (match?.[1] === undefined)
            throw new FileError(
                file,
                `${requirement}.${name}`,
                "is not bound to a number",
            );
        return { value: Number(match[1]), unit: match[2] ?? null };
    }
    throw new FileError(
        directory,
        requirement,
        "is no requirement of the models",
    );
}

/** A count: the value of a threshold that has no unit. */
export function countOf(threshold: Threshold, name: string): number {
    if (threshold.unit !== null)
        throw new FileError("model", name, "is a count and has no unit");
    return threshold.value;
}

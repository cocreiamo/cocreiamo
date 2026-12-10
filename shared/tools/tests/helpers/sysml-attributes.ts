// The value of an `attribute` of a requirement, read from its `.sysml` file: the number a test
// compares a configuration with. It reads the text of one file; the exported model is the lib `sysml.ts`.
import { readFileSync } from "node:fs";

export interface Attribute {
    readonly value: number;
    readonly unit: string | undefined;
}

/** `attribute <name> : <type> = <number> [SI::<unit>];` in `file`; fails when there is none. */
export function attributeOf(file: string, name: string): Attribute {
    const match = new RegExp(
        String.raw`attribute\s+${name}\s*:\s*[\w:]+\s*=\s*(-?\d+(?:\.\d+)?)\s*(?:\[SI::(\w+)\])?\s*;`,
    ).exec(readFileSync(file, "utf8"));
    if (match?.[1] === undefined)
        throw new Error(`${file}: no attribute ${name}`);
    return { value: Number(match[1]), unit: match[2] };
}

// What a step hands to the next ones: lines `name=value` appended to the file GitHub names in
// GITHUB_OUTPUT. A value with a line break is written as a block, so no character of it is read as a
// new line of the file.
import { appendFileSync } from "node:fs";
import { randomBytes } from "node:crypto";

import { InputError } from "./standalone.ts";

/** One output, as GitHub reads it. */
export function outputLine(name: string, value: string): string {
    if (!/^[A-Za-z_][A-Za-z0-9_-]*$/.test(name)) {
        throw new InputError(name, "is not a name of an output");
    }
    if (!value.includes("\n")) return `${name}=${value}\n`;
    const delimiter = `EOF_${randomBytes(8).toString("hex")}`;
    return `${name}<<${delimiter}\n${value}\n${delimiter}\n`;
}

/** Appends `text` to the file of outputs, or prints it where there is none (a person running the command). */
export function writeOutputs(
    text: string,
    file: string | undefined = process.env["GITHUB_OUTPUT"],
): void {
    if (file === undefined || file === "") process.stdout.write(text);
    else appendFileSync(file, text);
}

/** Appends `text` to the summary of the step, or prints it where there is none. */
export function writeSummary(
    text: string,
    file: string | undefined = process.env["GITHUB_STEP_SUMMARY"],
): void {
    if (file === undefined || file === "") process.stdout.write(text);
    else appendFileSync(file, text);
}

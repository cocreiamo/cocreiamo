// The value a cache key comes from: the `NAME = "value"` line of a file (the pinned version of a tool
// in mise.toml, for example).
import { readFileSync } from "node:fs";

import { InputError } from "./standalone.ts";

import { outputLine } from "./output.ts";

/** The value of the line `variable = "value"` of `text`; the first one when there are several. */
export function valueOf(text: string, variable: string): string {
    if (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(variable)) {
        throw new InputError(
            "KEY_VARIABLE",
            `${JSON.stringify(variable)} is not a variable name`,
        );
    }
    const match = new RegExp(`^${variable} = "(.*)"$`, "m").exec(text);
    return match?.[1] ?? "";
}

export function cacheKeyOutput(file: string, variable: string): string {
    return outputLine("value", valueOf(readFileSync(file, "utf8"), variable));
}

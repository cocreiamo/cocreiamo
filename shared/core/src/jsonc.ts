// A JSONC file (comments and trailing commas), as wrangler reads its configuration, parsed to a value.
import { parse, printParseErrorCode, type ParseError } from "jsonc-parser";

import { FileError } from "./errors.ts";

export function parseJsonc(name: string, text: string): unknown {
    const errors: ParseError[] = [];
    const value: unknown = parse(text, errors, { allowTrailingComma: true });
    const first = errors[0];
    if (first !== undefined)
        throw new FileError(
            name,
            "",
            `${printParseErrorCode(first.error)} at offset ${String(first.offset)}`,
        );
    return value;
}

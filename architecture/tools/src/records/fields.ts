// The readers of the fields the records of architecture/ share: each returns a typed value or fails
// with a FileError that names the file and the field.
import { requiredString } from "../../../../shared/core/src/index.ts";
import type { Field } from "../../../../shared/core/src/index.ts";

export type Data = Record<string, unknown>;

export { requiredString };

export function optionalString(
    data: Data,
    name: string,
    field: Field,
): string | undefined {
    const value = data[name];
    if (value === undefined) return undefined;
    if (typeof value !== "string") throw field(name, "must be a string");
    return value;
}

export function stringList(data: Data, name: string, field: Field): string[] {
    const value = data[name];
    if (
        !Array.isArray(value) ||
        !value.every((item) => typeof item === "string")
    )
        throw field(name, "is required and must be a list of strings");
    return value as string[];
}

export function optionalStringList(
    data: Data,
    name: string,
    field: Field,
): string[] | undefined {
    return data[name] === undefined ? undefined : stringList(data, name, field);
}

export const DAY = /^\d{4}-\d{2}-\d{2}$/;

export function day(data: Data, name: string, field: Field): string {
    const value = requiredString(data, name, field);
    if (!DAY.test(value)) throw field(name, "must be a date as yyyy-mm-dd");
    return value;
}

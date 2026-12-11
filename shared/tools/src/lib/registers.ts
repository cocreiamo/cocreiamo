// The registers every lane adds to, one entry per file (requirement aRegisterEveryLaneAddsToHoldsOneEntryPerFile):
// two changes that add different entries never edit the same file. The pure part: each register's folder is
// given as {file name: its text}; reading the folders is the caller's.

import { entryFileOf } from "./in-house.ts";

export interface Register {
    /** The folder of the entries, from the root of the monorepo. */
    readonly folder: string;
    /** An entry's key, as written in a file (the first group). */
    readonly key: RegExp;
    /** The file that holds the entry of `key`. */
    readonly fileOf: (key: string) => string;
    /** A file with no entry: forbidden but for the schema (`schema`), or allowed (`helpers`, the vocabulary every entry shares). */
    readonly others: { readonly schema: string } | "helpers";
}

/** The file of `generated/` that holds the entry of `key`: the path without a leading dot, `\(name)` written `name`, `/` written `-`, then `.cue`. */
export function generatedFileOf(key: string): string {
    return `${key
        .replace(/^\./, "")
        .replace(/\\\(([A-Za-z_][A-Za-z0-9_]*)\)/g, "$1")
        .replaceAll("/", "-")}.cue`;
}

export const REGISTERS: readonly Register[] = [
    {
        folder: "shared/facts/in-house",
        key: /^inHouse:\s*"([^"]+)"\s*:/gm,
        fileOf: entryFileOf,
        others: { schema: "schema.cue" },
    },
    {
        folder: "generated",
        key: /^\s*generated:\s*"([^"]+)"\s*:/gm,
        fileOf: generatedFileOf,
        others: { schema: "schema.cue" },
    },
    {
        folder: ".github/pipeline",
        key: /^workflows:\s*"([^"]+)"\s*:/gm,
        fileOf: (name) => `${name}.cue`,
        others: "helpers",
    },
];

/** The faults of the registers: `folders` is {folder: {file name: its text}}, for each register of `registers`. */
export function registerFaults(
    folders: Readonly<Record<string, Readonly<Record<string, string>>>>,
    registers: readonly Register[] = REGISTERS,
): string[] {
    const faults: string[] = [];
    for (const register of registers) {
        const files = folders[register.folder] ?? {};
        for (const [name, text] of Object.entries(files).toSorted(([a], [b]) =>
            a.localeCompare(b),
        )) {
            const where = `${register.folder}/${name}`;
            const keys = [...text.matchAll(register.key)].map(
                (m) => m[1] ?? "",
            );
            if (keys.length === 0 && register.others === "helpers") continue;
            if (
                register.others !== "helpers" &&
                name === register.others.schema
            ) {
                if (keys.length > 0)
                    faults.push(
                        `${where} holds an entry; the schema holds none`,
                    );
                continue;
            }
            if (keys.length !== 1) {
                faults.push(`${where} holds ${keys.length} entries, not one`);
                continue;
            }
            const wanted = register.fileOf(keys[0] ?? "");
            if (wanted !== name)
                faults.push(
                    `${where} holds the entry of ${keys[0]}, which belongs in ${wanted}`,
                );
        }
    }
    return faults;
}

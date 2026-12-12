// The default licence of the organization's repositories (skills/licensing-repositories): a licence file
// of a repository (REUSE.toml, at the root or in a folder that is its own repository) that names a licence
// other than the default must declare the departure, in a comment line of the file itself:
//   # Departs from AGPL-3.0-or-later: <the reason, at least three words>
// The check reads the identifiers of the aggregate annotations of each file; the licence of each file of the tree is
// `reuse lint`'s (licenses:check). Whether a repository should have the licence it states is the founder's,
// confirmed in the chat (skills/recording-decisions, rule 8), and is not checked.
import { parseTomlText } from "../../../core/src/index.ts";

export const DEFAULT_LICENCE = "AGPL-3.0-or-later";
const DECLARATION =
    /^#[ \t]*Departs from AGPL-3\.0-or-later:[ \t]*(\S+[ \t]+){2,}\S+/m;

function identifiers(path: string, text: string): string[] {
    const parsed: unknown = parseTomlText(path, text);
    const annotations =
        typeof parsed === "object" && parsed !== null
            ? (parsed as Record<string, unknown>)["annotations"]
            : undefined;
    if (!Array.isArray(annotations)) return [];
    return annotations.flatMap((entry: unknown) => {
        // Only the annotations that aggregate state the licence of the repository; an override states
        // the licence of a file adapted from another project, which keeps its own.
        const table =
            typeof entry === "object" && entry !== null
                ? (entry as Record<string, unknown>)
                : {};
        const value =
            table["precedence"] === "aggregate"
                ? table["SPDX-License-Identifier"]
                : undefined;
        return Array.isArray(value)
            ? value.map(String)
            : value === undefined
              ? []
              : [String(value)];
    });
}

/** The faults of the REUSE declarations (path to text): a licence that is not the default, with no declared departure. */
export function licenceFaults(files: ReadonlyMap<string, string>): string[] {
    const faults: string[] = [];
    for (const [path, text] of [...files].toSorted((a, b) =>
        a[0].localeCompare(b[0]),
    )) {
        const others = [
            ...new Set(
                identifiers(path, text).filter((id) => id !== DEFAULT_LICENCE),
            ),
        ];
        if (others.length > 0 && !DECLARATION.test(text))
            faults.push(
                `${path} states ${others.join(", ")} and does not declare the departure from ${DEFAULT_LICENCE} (a comment line "# Departs from ${DEFAULT_LICENCE}: <reason>")`,
            );
    }
    return faults;
}

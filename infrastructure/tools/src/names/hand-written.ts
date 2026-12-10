// The names the infrastructure shares with the organization are written once, in CUE
// (infrastructure/names/names.cue and shared/facts); the HCL reads them from generated JSON. This is
// the contract test of that boundary where generation cannot reach: a string literal in a unit that
// spells such a name is a name written by hand, which can drift from the fact.
import { facts } from "../../../../shared/core/src/index.ts";
import { names } from "../generated/names.ts";

export interface Violation {
    readonly file: string;
    readonly line: number;
    readonly name: string;
}

/** The names that have one source: Environments, the secrets they hold and the identifiers of the sites' buckets and bindings. */
export function sharedNames(): readonly string[] {
    const found = new Set<string>();
    for (const environment of Object.values(names.environments)) {
        found.add(environment.name);
    }
    for (const secrets of Object.values(facts.secretSets)) {
        for (const secret of secrets) found.add(secret);
    }
    for (const site of Object.values(facts.sites)) {
        found.add(site.bucket);
        found.add(site.binding);
    }
    return [...found].toSorted();
}

/** Whether a literal is a name of the shared kind on this line: a secret or a binding, whatever the line, an Environment or a bucket only where the attribute says so (`name = "mirror"` of a ruleset is another name). */
function isSharedKind(name: string, line: string): boolean {
    if (/^\s*(resource|data|module|variable|output)\s/.test(line)) return false;
    if (/^[A-Z][A-Z0-9_]*$/.test(name)) return true;
    return /\b(environment|bucket|bucket_name)\s*=/.test(line);
}

/** Drops the comments of a file of HCL, keeping the line numbers. */
function withoutComments(text: string): string {
    return text
        .split("\n")
        .map((line) => line.replace(/^\s*(#|\/\/).*$/, ""))
        .join("\n");
}

/** The string literals in `files` ({path: text}) that spell a shared name; a generated file and a test of a unit hold names by design and are not given. */
export function handWrittenNames(
    files: Readonly<Record<string, string>>,
    shared: readonly string[] = sharedNames(),
): Violation[] {
    const found: Violation[] = [];
    for (const [file, text] of Object.entries(files)) {
        withoutComments(text)
            .split("\n")
            .forEach((line, index) => {
                // A key of a generated mapping, `local.env["updates"]`, is a reference and not a name.
                for (const literal of line.matchAll(/(?<!\[)"([^"$]+)"/g)) {
                    const name = literal[1] ?? "";
                    if (shared.includes(name) && isSharedKind(name, line))
                        found.push({ file, line: index + 1, name });
                }
            });
    }
    return found;
}

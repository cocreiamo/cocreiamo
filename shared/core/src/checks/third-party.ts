// Every folder of third_party/ carries a METADATA.toml (its upstream, the commit it is based on, its
// licence and our patches). This was a shell loop in mise.toml; it is a function of the file names,
// so its companion (tests/third-party.test.ts) feeds it a folder without the file.
import { existsSync, readdirSync, statSync } from "node:fs";
import { join } from "node:path";

export interface Violation {
    readonly folder: string;
    readonly message: string;
}

/** The folders of `entries` that lack `METADATA.toml`; `has` says whether a file exists. */
export function missingMetadata(
    entries: readonly string[],
    has: (folder: string) => boolean,
): Violation[] {
    return entries
        .filter((folder) => !has(folder))
        .map((folder) => ({
            folder,
            message: `${folder}: has no METADATA.toml`,
        }));
}

/** The check of a tree: reads `<root>/third_party`. */
export function checkThirdParty(root: string): Violation[] {
    const directory = join(root, "third_party");
    const folders = readdirSync(directory)
        .filter((name) => statSync(join(directory, name)).isDirectory())
        .toSorted()
        .map((name) => join("third_party", name));
    return missingMetadata(folders, (folder) =>
        existsSync(join(root, folder, "METADATA.toml")),
    );
}

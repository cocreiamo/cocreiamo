// The faults of the list of in-house components (requirement everyInHouseComponentIsJustified).
// The pure part: the discovered entry points, the listed entries and the day; finding the entry points
// in the tree is the caller's.

export interface InHouseEntry {
    readonly verdict: string;
    readonly next_check?: string;
}

export interface InHouseInput {
    /** Entry points found in the tree: the files of bin folders and the main file of each Worker. */
    readonly found: readonly string[];
    /** Paths that exist in the tree, for the entries to point at. */
    readonly exists: (path: string) => boolean;
    readonly entries: Readonly<Record<string, InHouseEntry>>;
    /** Today, as YYYY-MM-DD. */
    readonly today: string;
}

/** The files of a bin folder and the main file of each Worker, from the tracked paths. */
export function componentPaths(
    tracked: readonly string[],
    mainOf: (wrangler: string) => string,
): string[] {
    const bins = tracked.filter(
        (path) =>
            !path.startsWith("third_party/") &&
            /(^|\/)bin\/[^/]+\.ts$/.test(path),
    );
    const workers = tracked
        .filter((path) => /^services\/[^/]+\/wrangler\.jsonc$/.test(path))
        .map(mainOf);
    return [...bins, ...workers].toSorted();
}

export function inHouseFaults(input: InHouseInput): string[] {
    const faults: string[] = [];
    for (const path of input.found)
        if (!(path in input.entries))
            faults.push(`${path} is an in-house component with no entry`);
    for (const [path, entry] of Object.entries(input.entries)) {
        if (!input.exists(path))
            faults.push(`${path} is an entry that points at nothing`);
        if (
            entry.verdict === "under-review" &&
            (entry.next_check ?? "") < input.today
        )
            faults.push(
                `${path} is under review past its next check ${entry.next_check ?? "(none)"}`,
            );
    }
    return faults;
}

/** The file of `shared/facts/in-house/` that holds the entry of `path`: the path without a leading dot and its `src` and `bin` folders, joined by dashes. */
export function entryFileOf(path: string): string {
    const parts = path
        .replace(/^\./, "")
        .replace(/\.ts$/, "")
        .split("/")
        .filter((part) => part !== "src" && part !== "bin");
    return `${parts.join("-")}.cue`;
}

/** The schema of the folder, which holds no entry. */
export const SCHEMA_FILE = "schema.cue";

const ENTRY_KEY = /^inHouse:\s*"([^"]+)"\s*:/gm;

/** The faults of the folder of entries (requirement aRegisterEveryLaneAddsToHoldsOneEntryPerFile): `files` is {file name: its text}. */
export function entryFileFaults(
    files: Readonly<Record<string, string>>,
): string[] {
    const faults: string[] = [];
    for (const [name, text] of Object.entries(files).toSorted(([a], [b]) =>
        a.localeCompare(b),
    )) {
        const keys = [...text.matchAll(ENTRY_KEY)].map((m) => m[1] ?? "");
        if (name === SCHEMA_FILE) {
            if (keys.length > 0)
                faults.push(`${name} holds an entry; the schema holds none`);
            continue;
        }
        if (keys.length !== 1) {
            faults.push(`${name} holds ${keys.length} entries, not one`);
            continue;
        }
        const wanted = entryFileOf(keys[0] ?? "");
        if (wanted !== name)
            faults.push(
                `${name} holds the entry of ${keys[0]}, which belongs in ${wanted}`,
            );
    }
    return faults;
}

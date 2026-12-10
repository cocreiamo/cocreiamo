// The units as written: what the tests of a unit and the pipeline rely on, read from the files.
// A unit without its own OpenTofu test is tested through the module it wires, so what it passes to
// the module and what it imports must match that module. The cells (ADR-0022) are the one template
// plus their inputs, and read nothing of another unit.

/** Whether a unit describes a resource or calls a module: a unit that only forgets what a cell holds has nothing to test. */
export function declaresAnything(tfTexts: readonly string[]): boolean {
    return tfTexts.some((text) => /^(resource|module|data) "/m.test(text));
}

export interface UnitShape {
    readonly name: string;
    readonly isCell: boolean;
    readonly tfTexts: readonly string[];
    readonly hasTests: boolean;
}

export function untestedUnits(units: readonly UnitShape[]): string[] {
    return units
        .filter(
            (unit) =>
                !unit.isCell &&
                declaresAnything(unit.tfTexts) &&
                !unit.hasTests,
        )
        .map((unit) => unit.name);
}

export const SKIPPED_TESTS_NOW = 6;

/** The count of tests marked as skipped in the texts of the test files. */
export function skippedTests(texts: readonly string[]): number {
    return texts.reduce(
        (sum, text) =>
            sum +
            (text.match(/^\s*(?:test|it|describe)\.(?:skip|todo)\b/gm) ?? [])
                .length,
        0,
    );
}

// ---- the graph of the units is written ----------------------------------------------
const READ = /"\$\{get_terragrunt_dir\(\)\}\/\.\.\/([\w-]+)\//g;
const DECLARED =
    /dependency\s+"[\w-]+"\s*\{[^}]*config_path\s*=\s*"\.\.\/([\w-]+)"/gs;

/** The units whose file the text reads and for which it declares no dependency. */
export function undeclared(text: string): string[] {
    const declared = new Set(
        [...text.matchAll(DECLARED)].map((m) => m[1] ?? ""),
    );
    return [...new Set([...text.matchAll(READ)].map((m) => m[1] ?? ""))]
        .filter((unit) => !declared.has(unit))
        .toSorted();
}

// ---- a cell ------------------------------------------------------------------------------
const FORBIDDEN =
    /^\s*(dependency|dependencies)\b|terraform_remote_state|sops_decrypt_file\(\s*"(?!\$\{get_terragrunt_dir\(\)\}\/inputs\.enc\.yaml")/m;

export function readsAPeer(text: string): boolean {
    return FORBIDDEN.test(text);
}

const MODULE_SOURCE = /module "\w+" \{[^}]*?source\s*=\s*"([^"]+)"/g;

export function moduleSources(text: string): string[] {
    return [...text.matchAll(MODULE_SOURCE)].map((m) => m[1] ?? "");
}

/** The module of a cell takes nothing but the contract. */
export function cellModuleFaults(
    files: Readonly<Record<string, string>>,
): string[] {
    const faults: string[] = [];
    for (const [name, text] of Object.entries(files)) {
        if (text.includes("terraform_remote_state"))
            faults.push(`${name}: reads another state`);
        if (
            !moduleSources(text).every(
                (source) => source === "../platform-contract",
            )
        )
            faults.push(`${name}: takes more than the contract`);
    }
    return faults;
}

/** The unit that reads the file of another by a path that is not its own inputs. */
export function inputOffenders(
    units: Readonly<Record<string, string>>,
): [string, string][] {
    const found: [string, string][] = [];
    for (const [unit, text] of Object.entries(units))
        for (const m of text.matchAll(/sops_decrypt_file\("([^"]+)"/g))
            if (
                !(m[1] ?? "").startsWith(
                    "${get_terragrunt_dir()}/inputs.enc.yaml",
                )
            )
                found.push([unit, m[1] ?? ""]);
    return found;
}

export function dependsOnAnotherCell(
    name: string,
    text: string,
    others: readonly string[],
): boolean {
    return (
        /config_path|paths\s*=/.test(text) ||
        others.some((other) => other !== name && text.includes(`/${other}`))
    );
}

/** The keys of one cell that begin with the codename of another, and the keys two cells hold. */
export function codenameOfKey(key: string): string {
    return /^([a-z]+-[a-z]+)-/.exec(key)?.[1] ?? "";
}

export function keysInMoreThanOne(
    byCell: Readonly<Record<string, readonly string[]>>,
): string[] {
    const seen = new Map<string, string>();
    const twice: string[] = [];
    for (const [cell, keys] of Object.entries(byCell))
        for (const key of keys) {
            const before = seen.get(key);
            if (before !== undefined && before !== cell) twice.push(key);
            seen.set(key, cell);
        }
    return twice;
}

export const CONTRACT_KEYS = [
    "account_id",
    "folder",
    "registry_namespace_id",
    "sending_account",
];

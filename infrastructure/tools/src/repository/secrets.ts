// No name of a tenant in clear and no secret in clear: every encrypted file is encrypted with the
// key of its rule alone, with every value encrypted, and no real name of a tenant is in a file.
// Nothing here decrypts a file: the structure is read as sops leaves it.
const CODENAME = /^[a-z]+-[a-z]+$/;
/** The one name that cannot be hidden: it is in the address of the repository (ADR-0011). */
export const ORGANIZATION = "cocreiamo";
export const OTHER_KEYS = [
    "age",
    "pgp",
    "kms",
    "azure_kv",
    "hc_vault",
] as const;

export type Tree = unknown;

export function* leaves(value: Tree): Generator<unknown> {
    if (Array.isArray(value)) for (const item of value) yield* leaves(item);
    else if (value !== null && typeof value === "object")
        for (const item of Object.values(value)) yield* leaves(item);
    else yield value;
}

export interface Rule {
    readonly path_regex?: string;
    readonly gcp_kms?: string;
    readonly [key: string]: unknown;
}

/** A rule with another kind of key would let a file be read with a key kept outside the key service. */
export function ruleFaults(rules: readonly Rule[]): string[] {
    return rules
        .filter(
            (rule) =>
                Object.keys(rule).toSorted().join() !== "gcp_kms,path_regex",
        )
        .map(
            (rule) =>
                `a rule has fields other than a path and a key of the key service: ${JSON.stringify(rule)}`,
        );
}

interface Metadata {
    gcp_kms?: { resource_id: string }[] | null;
    [key: string]: unknown;
}

/** Faults of one encrypted file, given as it is stored. */
export function encryptedFaults(
    name: string,
    content: Readonly<Record<string, unknown>>,
    rules: readonly Rule[],
): string[] {
    const { sops, ...rest } = content;
    const metadata = (sops ?? {}) as Metadata;
    const matching = rules.filter((rule) =>
        new RegExp(rule.path_regex ?? "$^").test(name),
    );
    const rule = matching[0];
    if (rule === undefined) return [`${name}: no rule gives it a key`];
    const faults: string[] = [];
    const keys = new Set((metadata.gcp_kms ?? []).map((k) => k.resource_id));
    if (keys.size !== 1 || !keys.has(String(rule.gcp_kms)))
        faults.push(`${name}: not encrypted with the key of its rule alone`);
    for (const other of OTHER_KEYS)
        if (metadata[other])
            faults.push(`${name}: also encrypted with ${other}`);
    if (![...leaves(rest)].every((leaf) => String(leaf).startsWith("ENC[")))
        faults.push(`${name}: a value in clear`);
    return faults;
}

export function codenameFaults(
    tenants: Readonly<Record<string, unknown>>,
): string[] {
    const names = Object.keys(tenants).filter((name) => name !== "sops");
    return [
        ...names
            .filter((name) => !CODENAME.test(name))
            .map((name) => `${name} is not a codename`),
        ...(names.length > 0 ? [] : ["no tenant in the map"]),
    ];
}

/** {file: how many of `names` it holds}, never which. */
export function namesInClear(
    names: Iterable<string>,
    files: Readonly<Record<string, string>>,
): Record<string, number> {
    const wanted = [...new Set([...names].map((n) => n.toLowerCase()))].filter(
        (n) => !n.includes(ORGANIZATION),
    );
    const found: Record<string, number> = {};
    for (const [name, text] of Object.entries(files)) {
        const lower = text.toLowerCase();
        const hits = wanted.filter((n) => lower.includes(n)).length;
        if (hits > 0) found[name] = hits;
    }
    return found;
}

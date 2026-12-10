// Every dependency is pinned: a tool by an exact version that is in the lock file, an action by a
// commit, the container by a digest, a provider by a lock with its checksums.
export const COMMIT = /[0-9a-f]{40}/;
export const DIGEST = /sha256:[0-9a-f]{64}/;
export const EXACT_VERSION = /\d+\.\d+\.\d+/;

export interface LockedTool {
    readonly version: string;
}

export function toolFaults(
    tools: Readonly<Record<string, string>>,
    locked: Readonly<Record<string, readonly LockedTool[]>>,
): string[] {
    const faults: string[] = [];
    for (const [tool, version] of Object.entries(tools)) {
        if (!EXACT_VERSION.test(version))
            faults.push(`${tool} = ${version}: not an exact version`);
        if (!(locked[tool] ?? []).some((entry) => entry.version === version))
            faults.push(`${tool} ${version} is not in the lock file`);
    }
    return faults;
}

export function actionFaults(name: string, text: string): string[] {
    return [...text.matchAll(/uses:\s*\S+@(\S+)/g)]
        .map((m) => m[1] ?? "")
        .filter((ref) => !new RegExp(`^${COMMIT.source}$`).test(ref))
        .map((ref) => `${name}: ${ref} is not a commit`);
}

export interface Container {
    readonly image: string;
    readonly features: Readonly<Record<string, { readonly version: string }>>;
}

export function containerFaults(container: Container): string[] {
    const faults: string[] = [];
    if (!DIGEST.test(container.image))
        faults.push(`${container.image}: no digest`);
    for (const [feature, options] of Object.entries(container.features)) {
        if (!DIGEST.test(feature)) faults.push(`${feature}: no digest`);
        if (!EXACT_VERSION.test(options.version))
            faults.push(`${feature}: not an exact version`);
    }
    return faults;
}

/** `files` is {file name: text} of one unit; `lock` its lock file, or undefined. */
export function unitFaults(
    name: string,
    files: Readonly<Record<string, string>>,
    lock: string | undefined,
): string[] {
    const faults: string[] = [];
    const sources = new Set<string>();
    for (const [file, text] of Object.entries(files)) {
        for (const m of text.matchAll(
            /^\s*(?:required_)?version\s*=\s*"([^"]*)"/gm,
        )) {
            const version = m[1] ?? "";
            if (!/^\d+\.\d+\.\d+$/.test(version))
                faults.push(
                    `${name}/${file}: ${version} is not an exact version`,
                );
        }
        for (const m of text.matchAll(
            /source\s*=\s*"([\w-]+\/[\w-]+)"\n\s*version/g,
        ))
            sources.add(m[1] ?? "");
    }
    if (sources.size === 0) return faults;
    if (lock === undefined) return [...faults, `${name}: no lock file`];
    for (const source of [...sources].toSorted())
        if (!lock.includes(`/${source}"`))
            faults.push(`${name}: ${source} not locked`);
    const count = (needle: string): number => lock.split(needle).length - 1;
    if (count("hashes = [") !== count("provider "))
        faults.push(`${name}: a provider is locked without its checksums`);
    return faults;
}

/** A unit that requires another version of OpenTofu than the one the repository pins runs nowhere. */
export function requiredFaults(
    name: string,
    files: Readonly<Record<string, string>>,
    opentofu: string,
): string[] {
    const faults: string[] = [];
    for (const [file, text] of Object.entries(files))
        for (const m of text.matchAll(/required_version\s*=\s*"([^"]*)"/g))
            if (m[1] !== opentofu)
                faults.push(
                    `${name}/${file}: requires OpenTofu ${m[1] ?? ""}, the repository pins ${opentofu}`,
                );
    return faults;
}

export interface Pinned {
    readonly tools: Readonly<Record<string, string>>;
    readonly locked: Readonly<Record<string, readonly LockedTool[]>>;
    readonly workflows: Readonly<Record<string, string>>;
    readonly container: Container;
    /** {unit: [{file name: text}, lock file or undefined]}. */
    readonly units: Readonly<
        Record<
            string,
            readonly [Readonly<Record<string, string>>, string | undefined]
        >
    >;
    readonly opentofu: string;
}

export function pinningFaults(input: Pinned): string[] {
    const faults = toolFaults(input.tools, input.locked);
    for (const [name, text] of Object.entries(input.workflows))
        faults.push(...actionFaults(name, text));
    faults.push(...containerFaults(input.container));
    if (Object.keys(input.units).length === 0) faults.push("no unit found");
    for (const [name, [files, lock]] of Object.entries(input.units)) {
        faults.push(
            ...unitFaults(name, files, lock),
            ...requiredFaults(name, files, input.opentofu),
        );
    }
    return faults;
}

// The faults of the register of providers (requirement everyProviderInUseIsRegistered).
// The pure part: the OpenTofu providers the code declares and the register; reading the files is
// the caller's.

export interface ProvidersInput {
    /** The text of each tracked OpenTofu file, by path. */
    readonly files: Readonly<Record<string, string>>;
    /** The OpenTofu providers each entry of the register names, by entry. */
    readonly register: Readonly<Record<string, readonly string[]>>;
}

const declaration = /^\s*source\s*=\s*"([A-Za-z0-9-]+\/[A-Za-z0-9-]+)"\s*$/gm;

/**
 * The OpenTofu providers a file declares, as `namespace/type` in lower case. A module source has
 * a path or more than two segments and does not match.
 */
export function declaredProviders(text: string): string[] {
    return [...text.matchAll(declaration)].map((match) =>
        (match[1] ?? "").toLowerCase(),
    );
}

export function providerFaults(input: ProvidersInput): string[] {
    const used = new Map<string, string>();
    for (const [path, text] of Object.entries(input.files).toSorted())
        for (const source of declaredProviders(text))
            if (!used.has(source)) used.set(source, path);
    const registered = new Set(Object.values(input.register).flat());
    const faults: string[] = [];
    for (const [source, path] of [...used].toSorted())
        if (!registered.has(source))
            faults.push(
                `${source} is used in ${path} and named by no provider of the register`,
            );
    for (const [name, sources] of Object.entries(input.register).toSorted())
        for (const source of sources)
            if (!used.has(source))
                faults.push(
                    `${name} names ${source}, which no OpenTofu file uses`,
                );
    return faults;
}

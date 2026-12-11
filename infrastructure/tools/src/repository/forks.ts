// Every fork is declared under the name of its upstream (everyForkIsDeclaredUnderTheNameOfItsUpstream,
// decision 2026-12-09-a-fork-keeps-the-name-of-its-upstream). The name and its lack of a product prefix hold
// by construction in shared/facts/third-party.cue; this is the contract test at the boundary CUE cannot
// reach, the HCL of the unit source-control and the file it reads.

export interface ForkDeclaration {
    /** The `forks` of infrastructure/source-control/forks.generated.json. */
    readonly declared: readonly string[];
    /** The snapshots of third_party/, as `thirdParty` of the facts. */
    readonly snapshots: Readonly<Record<string, { readonly refresh: boolean }>>;
    /** The text of infrastructure/source-control/forks.tf. */
    readonly unit: string;
}

export function forkFaults(input: ForkDeclaration): string[] {
    const declared = new Set(input.declared);
    const faults = Object.entries(input.snapshots)
        .filter(([name, snapshot]) => snapshot.refresh && !declared.has(name))
        .map(
            ([name]) =>
                `third_party/${name} is refreshed from a fork the code does not declare`,
        );
    if (!input.unit.includes('file("${path.module}/forks.generated.json")'))
        faults.push(
            "source-control/forks.tf does not read the forks from forks.generated.json",
        );
    if (!/for_each\s*=\s*local\.forks\b/.test(input.unit))
        faults.push(
            "source-control/forks.tf declares forks that are not those of forks.generated.json",
        );
    return faults;
}

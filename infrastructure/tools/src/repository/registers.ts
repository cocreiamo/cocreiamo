// The registers can be read: deadlines.yaml, configured-by-hand.yaml, and the runbook of the restore drill.
export interface Deadline {
    readonly what?: unknown;
    readonly expires?: unknown;
    readonly renew?: unknown;
    readonly tenant?: unknown;
}

const DATE = /^\d{4}-\d{2}-\d{2}$/;
const FIELDS = ["what", "expires", "renew", "tenant"];

export function deadlineFaults(
    entries: readonly Deadline[],
    codenames: ReadonlySet<string>,
): string[] {
    const faults = entries.length > 0 ? [] : ["no deadline"];
    for (const entry of entries) {
        const keys = Object.keys(entry);
        if (
            !["what", "expires", "renew"].every((k) => keys.includes(k)) ||
            !keys.every((k) => FIELDS.includes(k))
        )
            faults.push(`${String(entry.what)}: a field is missing or unknown`);
        if (typeof entry.expires !== "string" || !DATE.test(entry.expires))
            faults.push(`${String(entry.what)}: expires is not a date`);
        if ("tenant" in entry && !codenames.has(String(entry.tenant)))
            faults.push(`${String(entry.what)}: not the codename of a tenant`);
    }
    const dates = entries
        .map((e) => e.expires)
        .filter((d): d is string => typeof d === "string" && DATE.test(d));
    if (dates.join() !== dates.toSorted().join())
        faults.push("the deadlines are not listed by date");
    return faults;
}

/** What a restore of the history of the status pages lacks: commands that name the database, the window the model holds, and a drill in the register of deadlines. */
export function restoreFaults(
    runbook: string,
    entries: readonly Deadline[],
    windowSeconds: number,
): string[] {
    const faults: string[] = [];
    for (const command of [
        "time-travel info status",
        "time-travel restore status",
    ])
        if (!runbook.includes(`d1 ${command}`))
            faults.push(`the runbook does not give \`wrangler d1 ${command}\``);
    const days = Math.floor(windowSeconds / 86400);
    if (!runbook.includes(`${String(days)} days`))
        faults.push(
            `the runbook does not say the window of ${String(days)} days`,
        );
    if (
        !entries.some((e) =>
            String(e.what ?? "").includes(
                "restore drill of the status database",
            ),
        )
    )
        faults.push("no restore drill among the deadlines");
    return faults;
}

export type ByHandRegister = Readonly<
    Record<string, readonly Readonly<Record<string, unknown>>[] | null>
>;

export function byHandFaults(
    register: ByHandRegister | null | undefined,
): string[] {
    const sections = Object.entries(register ?? {});
    const faults = sections.length > 0 ? [] : ["the register is empty"];
    for (const [section, entries] of sections) {
        if (entries === null || entries.length === 0)
            faults.push(`${section}: empty`);
        for (const entry of entries ?? [])
            if (
                !Object.keys(entry).every((key) =>
                    ["what", "why", "inventory"].includes(key),
                ) ||
                !entry["what"] ||
                !entry["why"]
            )
                faults.push(`${section}: an entry does not say what and why`);
    }
    return faults;
}

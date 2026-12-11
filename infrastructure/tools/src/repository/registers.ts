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

/** What every entry of the register says, but a section of what was evaluated and left out (`not_adopted`), which says what and why only. */
export const HAND_FIELDS = [
    "api",
    "exit",
    "next_check",
    "owner_role",
    "provider",
    "status",
    "what",
    "where_set",
    "why",
] as const;
const NOT_ADOPTED = "not_adopted";
const EXIT = /^(none|when|work): \S/;
const WORK_RECORD = /work\/[\w.-]+\.md/g;
const CLOSED = ["closed", "done", "resolved"];

/** The state line of a work record of the monorepo, `undefined` when it does not exist; the record is read through this function so a test can give another. */
export type RecordState = (name: string) => string | undefined;

export function byHandFaults(
    register: ByHandRegister | null | undefined,
    state: RecordState = () => "open",
): string[] {
    const sections = Object.entries(register ?? {});
    const faults = sections.length > 0 ? [] : ["the register is empty"];
    for (const [section, entries] of sections) {
        if (entries === null || entries.length === 0)
            faults.push(`${section}: empty`);
        for (const entry of entries ?? []) {
            const keys = Object.keys(entry).toSorted();
            if (section === NOT_ADOPTED) {
                if (
                    keys.join() !== "what,why" ||
                    !entry["what"] ||
                    !entry["why"]
                )
                    faults.push(
                        `${section}: an entry does not say what and why`,
                    );
                continue;
            }
            const name = String(entry["what"] ?? "").slice(0, 50);
            if (
                keys.filter((key) => key !== "inventory").join() !==
                    HAND_FIELDS.join() ||
                !Object.values(entry).every(Boolean)
            ) {
                faults.push(
                    `${section}: ${name}: the fields are not exactly ${HAND_FIELDS.join(", ")}`,
                );
                continue;
            }
            const exit = String(entry["exit"]);
            if (!EXIT.test(exit))
                faults.push(
                    `${section}: ${name}: exit is not none, when or work with a text`,
                );
            const records = exit.match(WORK_RECORD) ?? [];
            for (const record of records) {
                const found = state(record);
                if (found === undefined)
                    faults.push(
                        `${section}: ${name}: exit names ${record}, which does not exist`,
                    );
                else if (CLOSED.includes(found))
                    faults.push(
                        `${section}: ${name}: exit names ${record}, which is closed`,
                    );
            }
            if (exit.startsWith("work: ") && records.length === 0)
                faults.push(
                    `${section}: ${name}: exit says work and names no work record`,
                );
        }
    }
    return faults;
}

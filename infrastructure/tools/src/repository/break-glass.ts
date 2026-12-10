// What the code declares of the break-glass of the owners: a bypass of a rule is written only with the
// owners' role and in the mode that makes it a pull request (requirement
// theOwnersBypassOfARulesetIsOnlyThroughAPullRequest), and the drill of the way out is in the register of
// deadlines with a runbook (requirement theBreakGlassIsDrilledEveryQuarter).
const ALLOWED_MODES = new Set([
    '"pull_request"',
    "var.break_glass_bypass_mode",
]);
const ALLOWED_ACTORS = new Set(['"OrganizationAdmin"']);

/** `files` maps a name to the text of a file of code. */
export function bypassFaults(
    files: Readonly<Record<string, string>>,
): string[] {
    const faults: string[] = [];
    for (const [name, text] of Object.entries(files)) {
        for (const m of text.matchAll(/^\s*bypass_mode\s*=\s*(.+?)\s*$/gm))
            if (!ALLOWED_MODES.has(m[1] ?? ""))
                faults.push(`${name}: bypass_mode ${m[1] ?? ""}`);
        for (const block of text.matchAll(
            /bypass_actors\b[^{]*\{([\s\S]*?)\n\s*\}/g,
        )) {
            const actor = /actor_type\s*=\s*(.+?)\s*$/m.exec(block[1] ?? "");
            if (actor === null || !ALLOWED_ACTORS.has(actor[1] ?? ""))
                faults.push(
                    `${name}: a bypass actor that is not the owners' role`,
                );
        }
    }
    const declared = Object.values(files).join("\n");
    if (
        declared.includes('variable "break_glass_bypass_mode"') &&
        !/variable "break_glass_bypass_mode"[\s\S]*?condition\s*=\s*var\.break_glass_bypass_mode == "pull_request"/.test(
            declared,
        )
    )
        faults.push(
            "the variable of the bypass mode does not refuse any other mode",
        );
    return faults;
}

export interface Deadline {
    readonly what: string;
    readonly renew: string;
}

export function drillFaults(
    deadlines: readonly Deadline[],
    runbook: string | null,
): string[] {
    const drills = deadlines.filter(
        (d) => d.what.includes("break-glass") && d.what.includes("drill"),
    );
    if (drills.length !== 1)
        return [
            `${String(drills.length)} entries of the drill in deadlines.yaml, not one`,
        ];
    const faults: string[] = [];
    const renew = drills[0]?.renew ?? "";
    if (!renew.includes("three months") || !renew.includes("break-glass.md"))
        faults.push(
            "the entry does not say to repeat every three months nor name the runbook",
        );
    if (runbook === null) faults.push("no runbook");
    else
        for (const need of [
            "## Drill",
            "## GitHub",
            "## Google Cloud",
            "## After",
        ])
            if (!runbook.includes(need))
                faults.push(`the runbook has no section ${need}`);
    return faults;
}

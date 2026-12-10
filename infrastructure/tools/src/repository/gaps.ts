// Every gap is registered: a problem report named gap-nnn in work/ with its sections and its fields.
const GAP_RECORD = /^\d{4}-\d{2}-\d{2}-gap-(\d{3})-[a-z0-9-]+$/;
export const GAP_SECTIONS = ["Description", "Evidence", "Log"] as const;
export const GAP_EVIDENCE = [
    "Component",
    "Version",
    "Impact",
    "Workaround",
    "Upstream",
    "Closed when",
] as const;

/** {GAP-nnn: [stem, text]} of the problem reports named gap-nnn in work/. */
export function gapRecords(
    files: Readonly<Record<string, string>>,
): Map<string, [string, string]> {
    const found = new Map<string, [string, string]>();
    for (const [name, text] of Object.entries(files)) {
        const parts = name.split("/");
        if (parts[0] !== "work" || parts.length !== 2 || !name.endsWith(".md"))
            continue;
        const stem = (parts[1] ?? "").slice(0, -".md".length);
        const named = GAP_RECORD.exec(stem);
        if (named !== null) found.set(`GAP-${named[1] ?? ""}`, [stem, text]);
    }
    return found;
}

export function frontMatterList(text: string, key: string): string[] {
    const match = new RegExp(`^${key}: \\[(.*)\\]$`, "m").exec(text);
    return match === null
        ? []
        : [...(match[1] ?? "").matchAll(/"([^"]*)"/g)].map((m) => m[1] ?? "");
}

/** `files` is {name: text} of the repository. */
export function gapFaults(files: Readonly<Record<string, string>>): string[] {
    const faults: string[] = [];
    const records = gapRecords(files);
    const ids = [...records.keys()].toSorted();
    if (
        ids.join() !==
        ids.map((_, i) => `GAP-${String(i + 1).padStart(3, "0")}`).join()
    )
        faults.push("the ids are not unique and sequential");
    for (const [stem, text] of records.values()) {
        if (!/^type: problem-report$/m.test(text))
            faults.push(`${stem}: not a problem report`);
        if (!/^state: (open|done|dropped)$/m.test(text))
            faults.push(`${stem}: state is neither open, done nor dropped`);
        for (const section of GAP_SECTIONS)
            if (!text.includes(`\n## ${section}\n`))
                faults.push(`${stem}: missing section ${section}`);
        for (const field of GAP_EVIDENCE)
            if (!new RegExp(`^- ${field}: \\S`, "m").test(text))
                faults.push(`${stem}: field ${field} is missing or empty`);
    }
    // Every GAP-nnn written in a file is a registered record.
    const mentions = new Map<string, Set<string>>();
    for (const [name, text] of Object.entries(files)) {
        if (name.startsWith("work/")) continue;
        mentions.set(name, new Set(text.match(/GAP-\d{3}/g) ?? []));
    }
    for (const [name, found] of mentions) {
        const unknown = [...found].filter((id) => !ids.includes(id)).toSorted();
        if (unknown.length > 0)
            faults.push(
                `${name}: [${unknown.map((u) => `'${u}'`).join(", ")}] not in work/`,
            );
    }
    // A workaround that is a repository path (the record's `touches`) names its code.
    for (const [gap, [stem, text]] of records) {
        for (const path of frontMatterList(text, "touches")) {
            if (!(path in files)) faults.push(`${stem}: ${path} is not a file`);
            else if (!mentions.get(path)?.has(gap))
                faults.push(`${path} does not name ${gap}`);
        }
    }
    return faults;
}

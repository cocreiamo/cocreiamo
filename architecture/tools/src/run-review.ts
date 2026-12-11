// The reading and writing of the monthly review: the directories it reads and the one file it writes.
import {
    existsSync,
    mkdirSync,
    readdirSync,
    readFileSync,
    writeFileSync,
} from "node:fs";
import { join } from "node:path";

import { decisionsOf, monthOf, openRisks, recordFor } from "./review.ts";
import type { Row, Stored } from "./review.ts";

export function readDir(directory: string): Stored[] {
    if (!existsSync(directory)) return [];
    return readdirSync(directory)
        .filter((name) => name.endsWith(".md"))
        .map((name) => name.slice(0, -3))
        .filter((stem) => stem !== "README" && stem !== "INDEX")
        .toSorted()
        .map((stem): Stored => [
            stem,
            readFileSync(join(directory, `${stem}.md`), "utf8"),
        ]);
}

/** The rows of the series: a header and comma separated values, with no quoted comma. */
export function readRows(file: string): Row[] {
    if (!existsSync(file)) return [];
    const [header, ...lines] = readFileSync(file, "utf8")
        .split(/\r?\n/)
        .filter((l) => l !== "");
    const names = (header ?? "").split(",");
    return lines.map((line) => {
        const cells = line.split(",");
        return Object.fromEntries(
            names.map((name, i) => [name, cells[i] ?? ""]),
        );
    });
}

/** Writes the record of the month under work/ unless it has one; returns the line to print. */
export function run(root: string, today: string, dryRun = false): string {
    const architecture = join(root, "architecture");
    const records = readDir(join(root, "work"));
    const decisions = readDir(join(architecture, "decisions")).map(
        ([stem]) => stem,
    );
    const made = recordFor(
        today,
        readRows(join(architecture, "metrics", "series.csv")),
        openRisks(readDir(join(architecture, "risks"))),
        records,
        decisionsOf(decisions, monthOf(today)),
        readRows(join(architecture, "metrics", "flow.csv")),
    );
    if (made === undefined)
        return `review: ${monthOf(today)} already has its record`;
    const [stem, text] = made;
    if (!dryRun) {
        mkdirSync(join(root, "work"), { recursive: true });
        writeFileSync(join(root, "work", `${stem}.md`), text);
    }
    return `review: wrote work/${stem}.md`;
}

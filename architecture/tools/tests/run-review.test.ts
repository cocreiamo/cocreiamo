// The reading and writing of the monthly review: the folders it reads and the one record it writes.
import {
    existsSync,
    mkdirSync,
    mkdtempSync,
    readFileSync,
    readdirSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { expect, test } from "vitest";

import { readDir, readRows, run } from "../src/run-review.ts";

function repository(): string {
    const root = mkdtempSync(join(tmpdir(), "review-"));
    mkdirSync(join(root, "architecture", "decisions"), { recursive: true });
    mkdirSync(join(root, "architecture", "risks"), { recursive: true });
    mkdirSync(join(root, "architecture", "metrics"), { recursive: true });
    writeFileSync(
        join(root, "architecture", "decisions", "2026-12-03-a-choice.md"),
        "x",
    );
    writeFileSync(
        join(root, "architecture", "risks", "r1.md"),
        "---\nstate: open\ntitle: A risk of the month\n---\nbody\n",
    );
    writeFileSync(
        join(root, "architecture", "metrics", "series.csv"),
        "week,measure,value\n2026-W49,lead-time,5\n",
    );
    return root;
}

test("a folder is read as its markdown files by stem, without the index files, and a missing folder is empty", () => {
    const root = mkdtempSync(join(tmpdir(), "read-"));
    writeFileSync(join(root, "b.md"), "B");
    writeFileSync(join(root, "a.md"), "A");
    writeFileSync(join(root, "README.md"), "R");
    writeFileSync(join(root, "INDEX.md"), "I");
    writeFileSync(join(root, "notes.txt"), "N");
    expect(readDir(root)).toEqual([
        ["a", "A"],
        ["b", "B"],
    ]);
    expect(readDir(join(root, "missing"))).toEqual([]);
});

test("the series is read as rows by header, with a missing cell empty, and a missing file is no row", () => {
    const root = mkdtempSync(join(tmpdir(), "rows-"));
    const file = join(root, "series.csv");
    writeFileSync(
        file,
        "week,measure,value\r\n2026-W49,lead-time,5\n\n2026-W50,flow\n",
    );
    expect(readRows(file)).toEqual([
        { week: "2026-W49", measure: "lead-time", value: "5" },
        { week: "2026-W50", measure: "flow", value: "" },
    ]);
    expect(readRows(join(root, "missing.csv"))).toEqual([]);
});

test("a dry run reports the record of the month and writes nothing", () => {
    const root = repository();
    expect(run(root, "2026-12-10", true)).toMatch(
        /^review: wrote work\/2026-12-10-review-of-the-processes-and-of-the-risks-2026-12\.md$/,
    );
    expect(existsSync(join(root, "work"))).toBe(false);
});

test("the record of the month is written once and a second run says the month has its record", () => {
    const root = repository();
    const line = run(root, "2026-12-10");
    const [name] = readdirSync(join(root, "work"));
    expect(line).toBe(`review: wrote work/${name}`);
    const text = readFileSync(join(root, "work", name ?? ""), "utf8");
    expect(text).toContain("A risk of the month");
    expect(text).toContain("lead-time: 5");
    expect(text).toContain("2026-12-03-a-choice");
    expect(run(root, "2026-12-20")).toBe(
        "review: 2026-12 already has its record",
    );
    expect(readdirSync(join(root, "work"))).toHaveLength(1);
});

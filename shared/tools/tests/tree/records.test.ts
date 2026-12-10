// The decision-record template. R14.
//
// The record tool takes a custom template from a path (`[templates].custom` of its configuration,
// joined to the directory of the configuration file) and has no way to inherit a configuration; so
// the template is shared and each repository's own configuration names it. This test runs the real
// tool (`adrs`) in a temporary directory: it is the contract test of that boundary.
import { commandRunner } from "../../../core/src/process.ts";
import { mkdirSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import { FileError, parseJsonText } from "../../../core/src/index.ts";
import { scratch, write } from "../helpers/scratch-repo.ts";

const TEMPLATE = resolve(
    import.meta.dirname,
    "../../../references/templates/adr-madr.md",
);

interface ListedRecord {
    readonly number: number;
    readonly title: string;
}

/** The records of the JSON the tool exports: its `adrs` list, each with a number and a title. */
function listedRecords(text: string): ListedRecord[] {
    const data = parseJsonText("adrs export json", text);
    const list =
        typeof data === "object" && data !== null && "adrs" in data
            ? data.adrs
            : undefined;
    if (!Array.isArray(list))
        throw new FileError("adrs export json", "adrs", "must be a list");
    return list.map((item: unknown, index): ListedRecord => {
        const record = item as { number?: unknown; title?: unknown };
        if (
            typeof record.number !== "number" ||
            typeof record.title !== "string"
        )
            throw new FileError(
                "adrs export json",
                `adrs[${String(index)}]`,
                "needs a number and a title",
            );
        return { number: record.number, title: record.title };
    });
}

/** The records the tool lists after creating one from `template`, in a repository of its own under `directory`. */
function numberedRecords(template: string, directory: string) {
    mkdirSync(join(directory, "docs", "adr"), { recursive: true });
    const config = join(directory, "adrs.toml");
    write(
        directory,
        "adrs.toml",
        'adr_dir = "docs/adr"\n' +
            'mode = "nextgen"\n' +
            "no_edit = true\n" +
            "[templates]\n" +
            'format = "madr"\n' +
            'variant = "full"\n' +
            `custom = "${template}"\n`,
    );
    // The configuration is named explicitly: a user-level one never counts.
    const env = { ...process.env, ADRS_CONFIG: config };
    const created = commandRunner.run("adrs", ["new", "A title"], {
        cwd: directory,
        env,
        stdio: "pipe",
    });
    if (created.status !== 0)
        throw new Error(`adrs new A title failed: ${created.stderr}`);
    const exported = commandRunner.run("adrs", ["export", "json"], {
        cwd: directory,
        env,
    });
    if (exported.status !== 0)
        throw new Error(`adrs export json failed: ${exported.stderr}`);
    return listedRecords(exported.stdout);
}

test("test_R14_record_template_gives_listed_records", () => {
    const records = numberedRecords(TEMPLATE, scratch());
    expect(records.map((record) => [record.number, record.title])).toEqual([
        [1, "A title"],
    ]);
});

test("test_R14_record_template_gives_listed_records_detects_violation", () => {
    // Plain MADR front matter has no `number`: the tool lists no record and shows no error.
    const directory = scratch();
    write(
        directory,
        "plain.md",
        "---\nstatus: {{ status | lower }}\ndate: {{ date }}\n---\n\n# {{ title }}\n",
    );
    expect(
        numberedRecords(
            join(directory, "plain.md"),
            join(directory, "repository"),
        ),
    ).toEqual([]);
});

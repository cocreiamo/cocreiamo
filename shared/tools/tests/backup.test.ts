// What is decided from text in the backup of the organization: the names, the listing of the bucket,
// the repositories the installation does not reach, and the manifest.
import { mkdirSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { afterEach, describe, expect, test } from "vitest";

import {
    archiveName,
    fullNamesOf,
    invalidJsonFiles,
    latestPrefix,
    readManifest,
    unreachedRepositories,
} from "../src/lib/backup.ts";
import { scratch } from "./helpers/scratch-repo.ts";

const made: string[] = [];
afterEach(() => {
    for (const path of made.splice(0))
        rmSync(path, { recursive: true, force: true });
});
function temporary(): string {
    const path = scratch();
    made.push(path);
    return path;
}

describe("the backup of the organization", () => {
    test("an archive is named after its repository", () => {
        expect(archiveName("cocreiamo/shared")).toBe("cocreiamo__shared");
    });

    test("the latest backup is the last day folder of the listing", () => {
        const listing =
            "                           PRE 2026-12-08/\n                           PRE 2026-12-09/\n2026-12-01 00:00:00  12 note.txt\n";
        expect(latestPrefix(listing)).toBe("2026-12-09/");
        expect(latestPrefix("")).toBeUndefined();
    });

    test("a repository the installation does not reach is reported, and one it reaches is not", () => {
        expect(unreachedRepositories(["o/a", "o/b"], ["o/a", "o/b"])).toEqual(
            [],
        );
        expect(unreachedRepositories(["o/a"], ["o/c", "o/a", "o/b"])).toEqual([
            "o/b",
            "o/c",
        ]);
    });

    test("the names of the repositories are read from the pages the platform returns", () => {
        const installation = [
            { repositories: [{ full_name: "o/b" }] },
            { repositories: [{ full_name: "o/a" }] },
        ];
        expect(fullNamesOf("x", installation, "repositories")).toEqual([
            "o/a",
            "o/b",
        ]);
        expect(fullNamesOf("x", [[{ full_name: "o/c" }], []])).toEqual(["o/c"]);
        expect(() => fullNamesOf("x", {})).toThrow("is not a list of pages");
    });

    test("a manifest that is empty or has a wrong field is refused with the file and the field", () => {
        const directory = temporary();
        const file = join(directory, "manifest.json");
        writeFileSync(file, '{"repositories": []}');
        expect(() => readManifest(file)).toThrow(
            "repositories: is empty or missing",
        );
        writeFileSync(
            file,
            '{"repositories": [{"repo": "o/a", "file": "f", "refs": "3", "sha256": "x", "bytes": 1}]}',
        );
        expect(() => readManifest(file)).toThrow(
            "repositories[0].refs: must be a number",
        );
        writeFileSync(
            file,
            '{"date": "d", "created": "c", "repositories": [{"repo": "o/a", "file": "f", "refs": 3, "sha256": "x", "bytes": 1}]}',
        );
        expect(readManifest(file).repositories).toHaveLength(1);
    });

    test("a file of data that is not valid JSON is named", () => {
        const directory = temporary();
        mkdirSync(join(directory, "data", "issues"), { recursive: true });
        writeFileSync(join(directory, "data", "ok.json"), "{}");
        writeFileSync(join(directory, "data", "issues", "bad.json"), "{");
        writeFileSync(join(directory, "data", "note.txt"), "{");
        expect(invalidJsonFiles(join(directory, "data"), directory)).toEqual([
            "data/issues/bad.json",
        ]);
    });
});

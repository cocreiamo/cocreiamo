// The restore drill against the tools of the machine (tar, git): a backup folder built the way the
// export builds it is restorable, and each fault of the drill is reported.
import { mkdirSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { afterEach, beforeEach, describe, expect, test } from "vitest";

import { capture } from "../../../core/src/index.ts";
import {
    checkBackupFolder,
    sha256Of,
    writeManifest,
} from "../../src/lib/backup.ts";
import type { BackupEntry } from "../../src/lib/backup.ts";
import { git, scratch } from "../helpers/scratch-repo.ts";

let root = "";
beforeEach(() => {
    root = scratch();
});
afterEach(() => {
    rmSync(root, { recursive: true, force: true });
});

/** A backup folder with one archive of a mirror clone with one commit and one JSON file; returns its entry. */
function backup(options: { json?: string } = {}): {
    directory: string;
    entry: BackupEntry;
} {
    const source = join(root, "source");
    git(root, "init", "-q", "-b", "main", source);
    git(source, "commit", "-q", "--allow-empty", "-m", "x");
    const stem = "o__a";
    const packed = join(root, "pack");
    mkdirSync(join(packed, stem, "data"), { recursive: true });
    git(
        root,
        "clone",
        "-q",
        "--mirror",
        source,
        join(packed, stem, "mirror.git"),
    );
    writeFileSync(
        join(packed, stem, "data", "issues.json"),
        options.json ?? "[]",
    );
    const directory = join(root, "out");
    mkdirSync(directory);
    const archive = join(directory, `${stem}.tar.gz`);
    capture("tar", ["-C", packed, "-czf", archive, stem]);
    const refs = capture("git", [
        "-C",
        join(packed, stem, "mirror.git"),
        "for-each-ref",
    ])
        .split("\n")
        .filter(Boolean).length;
    return {
        directory,
        entry: {
            repo: "o/a",
            file: `${stem}.tar.gz`,
            refs,
            sha256: sha256Of(archive),
            bytes: 1,
        },
    };
}

const drill = (directory: string, entry: BackupEntry): string[] => {
    const manifest = { date: "d", created: "c", repositories: [entry] };
    writeManifest(join(directory, "manifest.json"), manifest);
    return checkBackupFolder(
        directory,
        manifest,
        join(root, "work"),
        () => undefined,
    );
};

describe("the restore drill of a backup", () => {
    test("a backup built as the export builds it is complete and restorable", () => {
        const { directory, entry } = backup();
        expect(drill(directory, entry)).toEqual([]);
    });

    test("a sha256 that differs, a missing archive, a wrong count of refs and invalid JSON are each a fault", () => {
        const good = backup();
        expect(
            drill(good.directory, { ...good.entry, sha256: "0".repeat(64) }),
        ).toEqual(["o/a: sha256 differs from the manifest"]);
        expect(
            drill(good.directory, { ...good.entry, file: "gone.tar.gz" }),
        ).toEqual(["o/a: archive gone.tar.gz is missing"]);
        expect(
            drill(good.directory, { ...good.entry, refs: good.entry.refs + 1 }),
        ).toEqual([
            `o/a: ${String(good.entry.refs)} refs, the manifest says ${String(good.entry.refs + 1)}`,
        ]);
        rmSync(root, { recursive: true, force: true });
        root = scratch();
        const bad = backup({ json: "{" });
        expect(drill(bad.directory, bad.entry)).toEqual([
            "o/a: data/issues.json is not valid JSON",
        ]);
    });
});

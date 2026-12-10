// The files a check reads: tracked or not ignored, never `shared/`, `third_party/`, a submodule or
// a tracked file deleted from the working tree.
import { readdirSync, rmSync, statSync } from "node:fs";
import { join, relative } from "node:path";

import { expect, test } from "vitest";

import { verifies } from "../../core/src/testing.ts";
import { fullMatch, repositoryFiles } from "../src/lib/tree-files.ts";
import { git, scratch, scratchRepo, write } from "./helpers/scratch-repo.ts";

function trackedAndIgnoredFiles(repo: string): void {
    write(repo, ".gitignore", "ignored.txt\n.cache/\n");
    write(repo, "tracked.txt");
    write(repo, "new.txt");
    write(repo, "ignored.txt");
    write(repo, ".cache/x");
    git(repo, "add", ".gitignore", "tracked.txt");
}

const READ = [".gitignore", "new.txt", "tracked.txt"];

function everyFile(root: string): string[] {
    const found: string[] = [];
    const visit = (directory: string): void => {
        for (const name of readdirSync(directory)) {
            if (name === ".git") continue;
            const path = join(directory, name);
            if (statSync(path).isDirectory()) visit(path);
            else found.push(relative(root, path));
        }
    };
    visit(root);
    return found.toSorted();
}

verifies(
    "theFilesACheckReadsAreTheTrackedAndUnignoredOnes",
    () => {
        const repo = scratchRepo();
        trackedAndIgnoredFiles(repo);
        expect(repositoryFiles(repo)).toEqual(READ);
    },
    () => {
        const repo = scratchRepo();
        trackedAndIgnoredFiles(repo);
        expect(everyFile(repo)).not.toEqual(READ);
    },
);

test("test_the_files_a_check_reads_are_the_tracked_and_unignored_ones_vendored_tree", () => {
    const repo = scratchRepo();
    for (const name of [
        "a.txt",
        "shared/s.txt",
        "third_party/t.txt",
        "x/shared/s.txt",
        "x/third_party/t.txt",
    ])
        write(repo, name);
    expect(repositoryFiles(repo)).toEqual(["a.txt"]);
});

test("test_the_files_a_check_reads_are_the_tracked_and_unignored_ones_deleted_file", () => {
    const repo = scratchRepo();
    write(repo, "gone.txt");
    write(repo, "kept.txt");
    git(repo, "add", ".");
    git(repo, "commit", "-qm", "first");
    rmSync(join(repo, "gone.txt"));
    expect(repositoryFiles(repo)).toEqual(["kept.txt"]);
});

test("test_the_files_a_check_reads_are_the_tracked_and_unignored_ones_submodule", () => {
    const other = scratchRepo();
    write(other, "inner.txt");
    git(other, "add", ".");
    git(other, "commit", "-qm", "first");
    const repo = scratchRepo();
    git(repo, "submodule", "add", "-q", other, "sub");
    write(repo, "own.txt");
    const found = repositoryFiles(repo);
    expect(found).toContain("own.txt");
    expect(found.filter((name) => name.startsWith("sub/"))).toEqual([]);
    expect(found, "a submodule is a directory, not a file").not.toContain(
        "sub",
    );
});

test("test_the_files_a_check_reads_are_the_tracked_and_unignored_ones_relative_and_sorted", () => {
    const repo = scratchRepo();
    for (const name of ["b.txt", "a/z.txt", "a/b.txt", "a-b.txt"])
        write(repo, name);
    const found = repositoryFiles(repo);
    expect(found).toEqual(["a/b.txt", "a/z.txt", "a-b.txt", "b.txt"]);
    expect(found.every((name) => !name.startsWith("/"))).toBe(true);
});

test("test_the_files_a_check_reads_are_the_tracked_and_unignored_ones_not_a_repository", () => {
    expect(() => repositoryFiles(join(scratch(), "nowhere"))).toThrow(
        /git cannot list the files/,
    );
});

test("a pattern matches a whole path, with * inside a segment and ** across segments", () => {
    expect(fullMatch("agents/a/b.md", "agents/**/*.md")).toBe(true);
    expect(fullMatch("agents/b.md", "agents/**/*.md")).toBe(true);
    expect(fullMatch("agents/b.txt", "agents/**/*.md")).toBe(false);
    expect(fullMatch("a/b/c.md", "a/*.md")).toBe(false);
    expect(fullMatch("docs/adr/x", "docs/adr/*")).toBe(true);
    expect(
        fullMatch(".github/workflows/a.yml", ".github/workflows/*.y*ml"),
    ).toBe(true);
});

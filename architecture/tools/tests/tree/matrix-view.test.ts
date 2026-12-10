import { readdirSync, readFileSync } from "node:fs";
import { join, relative, resolve } from "node:path";

import { expect, test } from "vitest";

import { copiesOfTheMatrix, matrixText } from "../../src/model-sources.ts";

const root = resolve(import.meta.dirname, "../../../..");

function markdown(directory: string): Map<string, string> {
    const found = new Map<string, string>();
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        if (
            [
                ".git",
                ".cache",
                "node_modules",
                ".worktrees",
                ".claude",
                "third_party",
            ].includes(entry.name)
        )
            continue;
        const path = join(directory, entry.name);
        if (entry.isDirectory())
            for (const [k, v] of markdown(path)) found.set(k, v);
        else if (entry.name.endsWith(".md"))
            found.set(relative(root, path), readFileSync(path, "utf8"));
    }
    return found;
}

test("test_the_matrix_is_a_view_no_file_of_the_repository_holds_it", () => {
    expect(copiesOfTheMatrix(markdown(join(root, "architecture")))).toEqual([]);
});

test("test_the_matrix_is_a_view_detects_a_copy_kept_by_hand", () => {
    const copy = matrixText(
        new Map([["a", [{ kind: "clause", standard: "S", clause: "1" }]]]),
        new Map(),
        new Map(),
    );
    expect(copiesOfTheMatrix(new Map([["matrix.md", copy]]))).toEqual([
        "matrix.md",
    ]);
});

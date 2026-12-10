import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import {
    declaredIn,
    exempt,
    fnmatch,
    italianWords,
    SELF,
    textFaults,
    type Declared,
} from "../../src/lib/text-language.ts";
import { trackedText, type TextFile } from "../../src/lib/tracked-text.ts";
import { MONOREPO } from "../helpers/tree-roots.ts";

const typos = join(MONOREPO, "_typos.toml");
const declared = declaredIn(typos, readFileSync(typos, "utf8"));

interface Tree {
    readonly files: readonly TextFile[];
    readonly declared: Declared;
}
const check = (tree: Tree): string[] => textFaults(tree.files, tree.declared);

// An Italian page, for the companion.
const page = "Questo è tutto quello che abbiamo, perché sono anche già pronti.";
const faults = (name: string, text: string): string[] =>
    textFaults([{ name, text }], declared);

describe("text language", () => {
    test("a quotation of the founder, a page of another language and an exclusion are not faults", () => {
        expect(faults("docs/a.md", page)).toHaveLength(1);
        expect(faults("docs/a.md", `The founder said «${page}»`)).toEqual([]);
        expect(faults("www/src/it/a.md", page)).toEqual([]);
        expect(faults("docs/a.md", `words: ${page}`)).toEqual([]);
    });

    test("the patterns of the spell check read as globs and flags", () => {
        expect(fnmatch("a/b.lock", "*.lock")).toBe(true);
        expect(fnmatch("bazel-out/x", "bazel-*")).toBe(true);
        expect(fnmatch("x/bazel-out", "bazel-*")).toBe(false);
        expect(exempt("third_party/a", ["third_party/"])).toBe(true);
        expect(
            italianWords("words: questo questo\nquesto", ["(?m)^words: .*$"]),
        ).toBe(1);
    });
});

fitness("noTrackedTextReadsAsItalianOutsideQuotations", {
    check,
    conforming: {
        files: trackedText(
            MONOREPO,
            [],
            (name) => SELF.includes(name) || exempt(name, declared.excluded),
        ),
        declared,
    },
    violating: {
        input: { files: [{ name: "docs/a.md", text: page }], declared },
        violations: [
            "docs/a.md: 7 Italian words outside quotations; write it in English or quote the founder",
        ],
    },
});

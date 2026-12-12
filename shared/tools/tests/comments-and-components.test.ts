// What reads as commented-out Python, how the comments of a file are found, and which components a change touches.
import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, test } from "vitest";

import {
    comments,
    commentFaults,
    isPythonCode,
    syntaxesOf,
} from "../src/lib/comments-check.ts";
import {
    affectedComponents,
    affectedFolders,
    checksOf,
    declaresStaticCheck,
    renderShown,
    testsQuery,
} from "../src/lib/components.ts";

describe("commented-out Python", () => {
    test.each([
        "import os",
        "import os.path as p, sys",
        "from a.b import c",
        "from x import *",
        "def f(a, b):",
        "async def f() -> int:",
        "class A(B):",
        "try:",
        "finally:",
        "x = 1",
        "a, b = c, d",
        "x += f(1, 2)",
        "d[k] = {'a': 1}",
        "if x == 1:",
        "for i in range(3):",
        "return x",
        "raise",
        "del a",
        "run(a, b)",
        "a.b.c(1)",
    ])("%s is code", (text) => {
        expect(isPythonCode(text)).toBe(true);
    });

    test.each([
        "the tool reads the file",
        "Note: x",
        "if the file is there:",
        "return the answer to all",
        "f(1) is called",
        "",
        "a == b",
    ])("%j is prose", (text) => {
        expect(isPythonCode(text)).toBe(false);
    });

    test("an expression with a keyword between names is code", () => {
        expect(isPythonCode("x = a if b else c")).toBe(true);
        expect(isPythonCode("x = lambda a: a")).toBe(true);
    });
});

describe("the comments of a file", () => {
    test("a Python file is read by its tokens: a hash in a string is no comment and a triple string spans lines", () => {
        const text = [
            "x = '# not one'  # one",
            'y = """a',
            "# nor this",
            '"""',
            "# two",
            "z = 'a\\",
            "b'",
            "# three",
        ].join("\n");
        expect(comments("a.py", text, ["hash"])).toEqual([
            { line: 1, text: "one" },
            { line: 5, text: "two" },
            { line: 8, text: "three" },
        ]);
    });

    test("a Python file with a string that never closes falls back to the lines", () => {
        expect(comments("a.py", "x = 'open\n# c\n", ["hash"])).toEqual([
            { line: 2, text: "c" },
        ]);
        expect(comments("a.py", 'x = """open\n# c\n', ["hash"])).toEqual([
            { line: 2, text: "c" },
        ]);
    });

    test("a shebang on the first line is no comment, and a slash file has line and block comments", () => {
        expect(comments("a.sh", "#!/bin/sh\n# c\n", ["hash"])).toEqual([
            { line: 2, text: "c" },
        ]);
        const text = "/* a\n * b\n */\n// c\ncode(); // not read\n";
        expect(comments("a.ts", text, ["slash"])).toEqual([
            { line: 1, text: "a" },
            { line: 2, text: "b" },
            { line: 3, text: "" },
            { line: 4, text: "c" },
        ]);
    });

    test("the syntaxes come from the name, the suffix or the shebang, and a file of no known kind is not read", () => {
        expect(syntaxesOf("x.js", "")).toContain("slash");
        expect(syntaxesOf("x.ts", "")).toBeNull();
        expect(syntaxesOf("x.py", "")).toContain("hash");
        expect(syntaxesOf("run", "#!/bin/sh\n")).toEqual(["hash"]);
        expect(syntaxesOf("run", "plain")).toBeNull();
        expect(syntaxesOf("x.unknownsuffix", "")).toBeNull();
    });

    test("a to-do with no id and commented-out code are faults, and a to-do with an id is not", () => {
        const text = "# TODO: fix\n# TODO #12: fix\nx = 1\n# y = 2\n# a note\n";
        const faults = commentFaults("a.py", text, ["hash"]);
        expect(faults.map((f) => [f.line, f.what.split(":")[0]])).toEqual([
            [1, "a to-do with no task or issue id"],
            [4, "commented-out code"],
        ]);
    });
});

describe("the components a change touches", () => {
    test("the folders are those of the targets, sorted and once", () => {
        expect(
            affectedFolders([
                "//services/status:test",
                "//services/status:lib",
                "//architecture:model",
                "@external//x:y",
                "//:root",
            ]),
        ).toEqual(["", "architecture", "services/status"]);
    });

    test("the components among the affected folders, sorted", () => {
        expect(
            affectedComponents(
                ["www", "shared", "anima"],
                ["anima", "www", "x"],
            ),
        ).toEqual(["anima", "www"]);
    });

    test("the query of the tests quotes each label, and an empty change names none", () => {
        expect(testsQuery(["//a:t", "@b+c@1:d"])).toBe(
            `(tests(//...) intersect set("//a:t" "@b+c@1:d" )) union attr(tags, 'tree-wide', tests(//...))`,
        );
        expect(testsQuery([])).toContain('set("" )');
    });

    test("a folder that declares the static check runs it and the others run check", () => {
        expect(checksOf(["a", "b"], (f) => f === "a")).toEqual([
            { folder: "a", task: "static:check" },
            { folder: "b", task: "check" },
        ]);
    });

    test("a mise.toml declares the static check by its table", () => {
        const folder = mkdtempSync(join(tmpdir(), "static-"));
        expect(declaresStaticCheck(folder)).toBe(false);
        writeFileSync(join(folder, "mise.toml"), "[tasks.check]\n");
        expect(declaresStaticCheck(folder)).toBe(false);
        writeFileSync(
            join(folder, "mise.toml"),
            '[tasks.check]\n[tasks."static:check"]\n',
        );
        expect(declaresStaticCheck(folder)).toBe(true);
        mkdirSync(join(folder, "sub"));
        expect(declaresStaticCheck(join(folder, "sub"))).toBe(false);
    });

    test("the facts are printed one name=value per line, with the tests only when asked", () => {
        const shown = {
            components: ["a"],
            checks: [{ folder: "a", task: "check" }],
        };
        expect(renderShown(shown)).toEqual([
            'components=["a"]',
            'checks=[{"folder":"a","task":"check"}]',
        ]);
        expect(renderShown({ ...shown, tests: "//a:t" }).at(-1)).toBe(
            "tests=//a:t",
        );
    });
});

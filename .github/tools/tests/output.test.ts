import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { describe, expect, test } from "vitest";

import { cacheKeyOutput, valueOf } from "../src/cache-key.ts";
import { outputLine, writeOutputs } from "../src/output.ts";
import { parseBoolean, splitArguments, taskCommand } from "../src/task.ts";

describe("an output of a step", () => {
    test("is one line name=value", () => {
        expect(outputLine("branch", "due/scan-20261209")).toBe(
            "branch=due/scan-20261209\n",
        );
    });

    test("with a line break is a block that no line of it can end (the companion)", () => {
        const text = outputLine("body", "a\nEOF\nb");
        expect(text).toMatch(
            /^body<<EOF_[0-9a-f]{16}\na\nEOF\nb\nEOF_[0-9a-f]{16}\n$/,
        );
    });

    test("with a name that is not one is refused", () => {
        expect(() => outputLine("a b", "x")).toThrow(/not a name of an output/);
    });

    test("is appended to the file GitHub names", () => {
        const folder = mkdtempSync(join(tmpdir(), "output-"));
        const file = join(folder, "out");
        writeFileSync(file, "first=1\n");
        writeOutputs("second=2\n", file);
        expect(readFileSync(file, "utf8")).toBe("first=1\nsecond=2\n");
        rmSync(folder, { recursive: true });
    });
});

describe("the key of a cache", () => {
    const toml = 'A = "1"\nSYSML_PILOT_VERSION = "0.63.1"\nB = "2"\n';

    test("is the value of the line of the variable", () => {
        expect(valueOf(toml, "SYSML_PILOT_VERSION")).toBe("0.63.1");
        expect(cacheKeyOutput("/dev/null", "X")).toBe("value=\n");
    });

    test("is empty for a variable that is not there, and a name that is not a variable is refused (the companion)", () => {
        expect(valueOf(toml, "MISSING")).toBe("");
        expect(() => valueOf(toml, "A;B")).toThrow(/not a variable name/);
    });
});

describe("the task a reusable workflow was asked for", () => {
    test("splits its arguments on white space and runs through mise", () => {
        expect(splitArguments(" a  b\tc ")).toEqual(["a", "b", "c"]);
        expect(taskCommand("//shared:components:show", "abc --tests")).toEqual({
            program: "mise",
            args: ["run", "//shared:components:show", "abc", "--tests"],
        });
    });

    test("is refused when the name is not a task name (the companion)", () => {
        expect(() => taskCommand("x; rm -rf /", "")).toThrow(
            /not the name of a task/,
        );
    });

    test("reads true and false and nothing else", () => {
        expect(parseBoolean("W", "true")).toBe(true);
        expect(parseBoolean("W", "")).toBe(false);
        expect(() => parseBoolean("W", "yes")).toThrow(/true.*false/);
    });
});

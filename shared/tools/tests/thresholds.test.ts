// The thresholds of the requirements of a model, read from the text of its SysML files: the body of a
// requirement, the value and unit of one attribute, and a count that refuses a unit.
import { mkdirSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { afterEach, describe, expect, test } from "vitest";

import {
    countOf,
    readThreshold,
    requirementBody,
} from "../src/lib/thresholds.ts";
import { scratch } from "./helpers/scratch-repo.ts";

const made: string[] = [];
afterEach(() => {
    for (const path of made.splice(0))
        rmSync(path, { recursive: true, force: true });
});

/** A directory of models: each entry is a relative path and its text. */
function models(files: Readonly<Record<string, string>>): string {
    const root = scratch();
    made.push(root);
    for (const [path, text] of Object.entries(files)) {
        const file = join(root, path);
        mkdirSync(join(file, ".."), { recursive: true });
        writeFileSync(file, text);
    }
    return root;
}

describe("the body of a requirement", () => {
    test("is found by its short name and by its name", () => {
        const text =
            "requirement <'R15'> coreWithinBudget { attribute a : Real = 1; }\nrequirement plain{ x }";
        expect(requirementBody(text, "R15")).toBe(" attribute a : Real = 1; ");
        expect(requirementBody(text, "plain")).toBe(" x ");
    });

    test("holds nested braces up to the brace that closes it", () => {
        const text =
            "requirement <'R1'>  outer  {a { b { c } } d} requirement <'R2'> next { e }";
        expect(requirementBody(text, "R1")).toBe("a { b { c } } d");
        expect(requirementBody(text, "R2")).toBe(" e ");
    });

    test("is undefined for a requirement that is not there", () => {
        expect(requirementBody("requirement <'R1'> one { }", "R9")).toBe(
            undefined,
        );
        expect(requirementBody("requirement R1 { }", "R1")).toBe(" ");
    });

    test("an unclosed body runs to the end of the text, less its last character", () => {
        expect(requirementBody("requirement x { abc", "x")).toBe(" ab");
    });
});

describe("a threshold of a requirement", () => {
    test("is read with its unit from a model in a nested directory", () => {
        const root = models({
            "a/notes.txt":
                "requirement <'R1'> fast { attribute t : Real = 9; }",
            "a/b/model.sysml":
                "requirement <'R1'> fast {\n  attribute limit : ISQ::DurationValue = 2.5 [SI::s];\n}",
        });
        expect(readThreshold(root, "R1", "limit")).toEqual({
            value: 2.5,
            unit: "s",
        });
    });

    test("a unit without a package and a count without a unit", () => {
        const root = models({
            "one.sysml":
                "requirement <'R2'> sized { attribute size:Integer=40[MB]; attribute most : Integer = 7 ; }",
        });
        expect(readThreshold(root, "R2", "size")).toEqual({
            value: 40,
            unit: "MB",
        });
        expect(readThreshold(root, "R2", "most")).toEqual({
            value: 7,
            unit: null,
        });
    });

    test("the first model that holds the requirement answers", () => {
        const root = models({
            "a.sysml":
                "requirement <'R0'> other { attribute n : Integer = 1; }",
            "b.sysml": "requirement <'R3'> here { attribute n : Integer = 3; }",
        });
        expect(readThreshold(root, "R3", "n").value).toBe(3);
    });

    test("an attribute that is not a number is a fault of the file", () => {
        const root = models({
            "m.sysml":
                "requirement <'R4'> named { attribute n : String = \"many\"; }",
        });
        expect(() => readThreshold(root, "R4", "n")).toThrow(
            `${join(root, "m.sysml")}: R4.n: is not bound to a number`,
        );
        expect(() => readThreshold(root, "R4", "missing")).toThrow(
            "R4.missing: is not bound to a number",
        );
    });

    test("a requirement in no model is a fault of the directory, even when a file of another kind holds it", () => {
        const root = models({
            "m.sysml": "package empty { }",
            "R5.txt":
                "requirement <'R5'> elsewhere { attribute n : Integer = 1; }",
        });
        expect(() => readThreshold(root, "R5", "n")).toThrow(
            `${root}: R5: is no requirement of the models`,
        );
    });
});

describe("a count", () => {
    test("is the value of a threshold without a unit", () => {
        expect(countOf({ value: 4, unit: null }, "most")).toBe(4);
    });

    test("a threshold with a unit is not a count", () => {
        expect(() => countOf({ value: 4, unit: "s" }, "most")).toThrow(
            "model: most: is a count and has no unit",
        );
    });
});

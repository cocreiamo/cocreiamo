import { join } from "node:path";

import { describe, expect, test } from "vitest";

import { requireEnv } from "../src/command.ts";
import { FileError } from "../src/errors.ts";
import {
    loadRecord,
    loadYaml,
    parseTomlText,
    parseYamlText,
    requiredString,
    splitFrontMatter,
} from "../src/load.ts";

const fixtures = join(import.meta.dirname, "fixtures");

describe("a record", () => {
    test("is read into typed data and a body", () => {
        const record = loadRecord(
            join(fixtures, "record.md"),
            (data, field) => ({ id: requiredString(data, "id", field) }),
        );
        expect(record.data.id).toBe("2026-12-09-example");
        expect(record.body.trim()).toBe("The body.");
    });

    test("fails with the file and the field when a required field is missing", () => {
        const file = join(fixtures, "record.md");
        expect(() =>
            loadRecord(file, (data, field) =>
                requiredString(data, "words", field),
            ),
        ).toThrow(
            new FileError(
                file,
                "words",
                "is required and must be a non-empty string",
            ),
        );
    });

    test("fails with the file when there is no front matter", () => {
        expect(() => splitFrontMatter("x.md", "no front matter")).toThrow(
            /x\.md: has no front matter/,
        );
    });
});

describe("a file with a schema", () => {
    test("fails with the file and the field of the first fault", () => {
        const file = join(fixtures, "deadlines-bad.yaml");
        expect(() => loadYaml(file, "deadlines")).toThrow(FileError);
        expect(() => loadYaml(file, "deadlines")).toThrow(
            /deadlines-bad\.yaml: \/0: must have required property 'renew'/,
        );
    });
});

describe("the parsers", () => {
    test("a YAML that is not well formed fails with the file", () => {
        expect(() => parseYamlText("a.yaml", "a: [")).toThrow(
            /a\.yaml: is not well formed/,
        );
    });

    test("a TOML that is not well formed fails with the file", () => {
        expect(() => parseTomlText("a.toml", "a = ")).toThrow(
            /a\.toml: is not well formed/,
        );
    });
});

describe("the environment of a command", () => {
    test("is read through the declared names", () => {
        const values = requireEnv(["A", "B"] as const, { A: "1", B: "2" });
        expect(values.A + values.B).toBe("12");
    });

    test("a name that is not set fails before anything runs, naming it", () => {
        expect(() => requireEnv(["A", "B"] as const, { A: "1" })).toThrow(
            /environment: B: is not set/,
        );
    });
});

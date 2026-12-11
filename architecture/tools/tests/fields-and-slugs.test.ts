// The readers of the fields of the records, the slug of a title and the fields of a record that is not YAML.
import { expect, test } from "vitest";

import { FileError, fieldOf } from "../../../shared/core/src/index.ts";
import {
    day,
    optionalString,
    optionalStringList,
    stringList,
} from "../src/records/fields.ts";
import { postmortem, risk } from "../src/records/records.ts";
import { readFields, titleSlug } from "../src/review.ts";

const field = fieldOf("records/x.md");

test("an optional string is absent, a string, or a refusal naming the field", () => {
    expect(optionalString({}, "a", field)).toBeUndefined();
    expect(optionalString({ a: "x" }, "a", field)).toBe("x");
    expect(() => optionalString({ a: 3 }, "a", field)).toThrow(FileError);
    expect(() => optionalString({ a: 3 }, "a", field)).toThrow(/a/);
});

test("a list of strings is required, and an optional one may be absent", () => {
    expect(stringList({ l: ["a", "b"] }, "l", field)).toEqual(["a", "b"]);
    expect(() => stringList({}, "l", field)).toThrow(/list of strings/);
    expect(() => stringList({ l: ["a", 1] }, "l", field)).toThrow(FileError);
    expect(optionalStringList({}, "l", field)).toBeUndefined();
    expect(optionalStringList({ l: ["a"] }, "l", field)).toEqual(["a"]);
    expect(() => optionalStringList({ l: "a" }, "l", field)).toThrow(FileError);
});

test("a day is yyyy-mm-dd and nothing else", () => {
    expect(day({ d: "2026-12-10" }, "d", field)).toBe("2026-12-10");
    expect(() => day({ d: "10/12/2026" }, "d", field)).toThrow(/yyyy-mm-dd/);
});

test("a risk or a postmortem with a state that is not open or closed is refused", () => {
    expect(() => risk({ state: "maybe" }, field)).toThrow(/open or closed/);
    expect(() => postmortem({ state: "maybe", incident: "i" }, field)).toThrow(
        /open or closed/,
    );
});

test("a risk has the type risk", () => {
    expect(() => risk({ state: "open", type: "issue" }, field)).toThrow(
        /must be risk/,
    );
});

test("a slug is lower case, cut at a word boundary, and never empty", () => {
    expect(titleSlug("A Title, With Marks!")).toBe("a-title-with-marks");
    expect(titleSlug("one two three four", 12)).toBe("one-two");
    expect(titleSlug("!!!")).toBe("item");
});

test("the fields of a record with no front matter or with a front matter that is not YAML are empty", () => {
    expect(readFields("no front matter here")).toEqual({});
    expect(readFields("---\nstate: [open\n---\n")).toEqual({});
    expect(readFields("---\nstate: open\n---\n")).toEqual({ state: "open" });
});

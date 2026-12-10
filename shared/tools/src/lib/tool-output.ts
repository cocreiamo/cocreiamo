// The machine-readable output of the tools that check the files of the tree (licences, workflows,
// formatting, spelling, shell and TypeScript lint), read into findings. Each reader validates the
// shape of the output and fails with a FileError that names the tool when it is not what the tool is
// documented to print, so a change of the tool's format breaks here and not as a silent pass. The
// contract tests (tests/tree/files.test.ts) run each real tool on a small wrong input and read it
// with these.
import { FileError, parseJsonText } from "../../../core/src/index.ts";

type Mapping = Readonly<Record<string, unknown>>;

function mapping(tool: string, value: unknown, what: string): Mapping {
    if (typeof value !== "object" || value === null || Array.isArray(value))
        throw new FileError(tool, "", `${what} is not an object`);
    return value as Mapping;
}

function list(tool: string, value: unknown, what: string): readonly unknown[] {
    if (!Array.isArray(value))
        throw new FileError(tool, "", `${what} is not a list`);
    return value as readonly unknown[];
}

function text(tool: string, value: unknown, what: string): string {
    if (typeof value !== "string")
        throw new FileError(tool, "", `${what} is not a string`);
    return value;
}

/** `reuse lint --json`: what is not compliant, as `<category>: <path>`. */
export function reuseFindings(output: string): string[] {
    const report = mapping(
        "reuse",
        parseJsonText("reuse", output),
        "the report",
    );
    const nonCompliant = mapping(
        "reuse",
        report["non_compliant"],
        "non_compliant",
    );
    return Object.entries(nonCompliant).flatMap(([category, items]) =>
        list("reuse", items, category).map(
            (item) =>
                `${category}: ${typeof item === "string" ? item : JSON.stringify(item)}`,
        ),
    );
}

/** `actionlint -format '{{json .}}'`: `null` or a list of findings. */
export function actionlintFindings(output: string): string[] {
    const parsed = parseJsonText(
        "actionlint",
        output.trim() === "" ? "null" : output,
    );
    if (parsed === null) return [];
    return list("actionlint", parsed, "the output").map((item) => {
        const finding = mapping("actionlint", item, "a finding");
        return `${text("actionlint", finding["filepath"], "filepath")}:${String(finding["line"])}: ${text("actionlint", finding["message"], "message")}`;
    });
}

/** `zizmor --format json`: a list of findings, each with its audit and the places it is found. */
export function zizmorFindings(output: string): string[] {
    return list("zizmor", parseJsonText("zizmor", output), "the output").map(
        (item) => {
            const finding = mapping("zizmor", item, "a finding");
            return `${text("zizmor", finding["ident"], "ident")}: ${text("zizmor", finding["desc"], "desc")}`;
        },
    );
}

/** `typos --format json`: one JSON object per line, the misspellings (`type` is `typo`). */
export function typosFindings(output: string): string[] {
    return output
        .split("\n")
        .filter((line) => line.trim() !== "")
        .map((line) => mapping("typos", parseJsonText("typos", line), "a line"))
        .filter((entry) => entry["type"] === "typo")
        .map(
            (entry) =>
                `${text("typos", entry["path"], "path")}:${String(entry["line_num"])}: ${text("typos", entry["typo"], "typo")}`,
        );
}

/** `shellcheck --format=json`: a list of comments. */
export function shellcheckFindings(output: string): string[] {
    return list(
        "shellcheck",
        parseJsonText("shellcheck", output),
        "the output",
    ).map((item) => {
        const comment = mapping("shellcheck", item, "a comment");
        return `${text("shellcheck", comment["file"], "file")}:${String(comment["line"])}: SC${String(comment["code"])} ${text("shellcheck", comment["message"], "message")}`;
    });
}

/** `oxlint --format json`: the diagnostics (warnings count: the check runs with `--deny-warnings`). */
export function oxlintFindings(output: string): string[] {
    const report = mapping(
        "oxlint",
        parseJsonText("oxlint", output),
        "the report",
    );
    return list("oxlint", report["diagnostics"], "diagnostics").map((item) => {
        const diagnostic = mapping("oxlint", item, "a diagnostic");
        return `${text("oxlint", diagnostic["filename"], "filename")}: ${text("oxlint", diagnostic["message"], "message")}`;
    });
}

/** `prettier --list-different`: one path per line. */
export function prettierFindings(output: string): string[] {
    return output.split("\n").filter((line) => line.trim() !== "");
}

/** `taplo fmt --check` has no machine-readable output: its exit status is the verdict, and its error lines name the files (`the file is not properly formatted path="..."`). */
export function taploFindings(errorOutput: string): string[] {
    return [
        ...errorOutput.matchAll(/not properly formatted path="([^"]+)"/g),
    ].flatMap((m) => (m[1] === undefined ? [] : [m[1]]));
}

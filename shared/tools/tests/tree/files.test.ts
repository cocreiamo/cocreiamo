// What the repository's own files must satisfy. R7 to R13. Each check runs a tool of the machine on the
// repository and reads its machine-readable output (src/lib/tool-output.ts); its companion runs the same
// tool on a small input that is deliberately wrong and expects findings. Where a tool has no machine
// format (taplo), the exit status is the verdict and the contract test reads the error line.
//
// R13 was ruff and shellcheck over the Python and shell of shared/. Python is going away with this
// migration, so ruff is no longer run; the same requirement is now oxlint and prettier over the
// TypeScript, and shellcheck over every shell script that is still there.
import {
    chmodSync,
    mkdirSync,
    mkdtempSync,
    readFileSync,
    rmSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

import { afterAll, describe, expect, test, vi } from "vitest";

import { monorepoFiles, shellScripts } from "../../src/lib/practice.ts";
import {
    actionlintFindings,
    oxlintFindings,
    prettierFindings,
    reuseFindings,
    shellcheckFindings,
    taploFindings,
    typosFindings,
    zizmorFindings,
} from "../../src/lib/tool-output.ts";
import { reuseLint } from "../helpers/reuse.ts";
import { runTool } from "../helpers/run-tool.ts";

// The tools read the whole tree: a licence check or a spelling pass takes longer than a unit test.
vi.setConfig({ testTimeout: 180_000 });

const ROOT = resolve(import.meta.dirname, "../../..");
const MONOREPO = resolve(ROOT, "..");

const scratch = mkdtempSync(join(tmpdir(), "shared-files-"));
afterAll(() => {
    rmSync(scratch, { recursive: true, force: true });
});
let counter = 0;
function tmp(): string {
    counter += 1;
    const directory = join(scratch, String(counter));
    mkdirSync(directory, { recursive: true });
    return directory;
}

/** A directory that is a git repository, as the tools that read a project need. */
function repository(): string {
    const directory = tmp();
    expect(runTool("git", ["init", "-q"], directory).status).toBe(0);
    return directory;
}

describe("R7: every file licensed", () => {
    test("test_R7_every_file_licensed", () => {
        const result = reuseLint(ROOT, ["--json"]);
        expect(reuseFindings(result.stdout)).toEqual([]);
        expect(result.status).toBe(0);
    });

    test("test_R7_every_file_licensed_detects_violation", () => {
        // The smallest honest negative: a directory with one file that carries no copyright and
        // licence information.
        const directory = tmp();
        writeFileSync(
            join(directory, "unlicensed.txt"),
            "no copyright, no licence\n",
        );
        const result = reuseLint(directory, ["--json"], ["--root", directory]);
        const findings = reuseFindings(result.stdout);
        expect(findings).toContain(
            `missing_copyright_info: ${join(directory, "unlicensed.txt")}`,
        );
        expect(result.status).not.toBe(0);
    });
});

const UNPINNED = `name: Bad
on: push
jobs:
  bad:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - run: echo \${{ github.event.pull_request.title }}
`;

const MISTYPED = `name: Bad
on: push
jobs:
  bad:
    runs-on: ubuntu-24.04
    steps:
      - run: echo \${{ nothing.here }}
`;

describe("R8, R9: the workflows", () => {
    test("test_R8_workflows_well_formed", () => {
        const result = runTool("actionlint", ["-format", "{{json .}}"], ROOT);
        expect(actionlintFindings(result.stdout)).toEqual([]);
        expect(result.status).toBe(0);
    });

    test("test_R8_workflows_well_formed_detects_violation", () => {
        const directory = repository();
        mkdirSync(join(directory, ".github", "workflows"), { recursive: true });
        writeFileSync(
            join(directory, ".github", "workflows", "bad.yml"),
            MISTYPED,
        );
        const result = runTool(
            "actionlint",
            ["-format", "{{json .}}"],
            directory,
        );
        const findings = actionlintFindings(result.stdout);
        expect(findings).toHaveLength(1);
        expect(findings[0]).toContain("undefined variable");
        expect(result.status).not.toBe(0);
    });

    test("test_R9_workflows_secure", () => {
        const result = runTool(
            "zizmor",
            ["--offline", "--format", "json", ".github/workflows"],
            MONOREPO,
        );
        expect(zizmorFindings(result.stdout)).toEqual([]);
        expect(result.status).toBe(0);
    });

    test("test_R9_workflows_secure_detects_violation", () => {
        const directory = tmp();
        const file = join(directory, "bad.yml");
        writeFileSync(file, UNPINNED);
        const result = runTool(
            "zizmor",
            ["--offline", "--format", "json", file],
            directory,
        );
        const findings = zizmorFindings(result.stdout);
        expect(findings.length).toBeGreaterThan(0);
        expect(findings.map((f) => f.split(":")[0])).toContain("unpinned-uses");
        expect(result.status).not.toBe(0);
    });
});

describe("R10, R11, R12: formatting and spelling", () => {
    test("test_R10_text_files_formatted", () => {
        // One configuration for the whole monorepo: the check runs at its root.
        const result = runTool("prettier", ["--list-different", "."], MONOREPO);
        expect(prettierFindings(result.stdout)).toEqual([]);
        expect(result.status).toBe(0);
    });

    test("test_R10_text_files_formatted_detects_violation", () => {
        const directory = tmp();
        writeFileSync(join(directory, "bad.yml"), "a:     1\nb:   [1,2 ,3]\n");
        const result = runTool(
            "prettier",
            ["--list-different", "bad.yml"],
            directory,
        );
        expect(prettierFindings(result.stdout)).toEqual(["bad.yml"]);
        expect(result.status).not.toBe(0);
    });

    test("test_R11_toml_files_formatted", () => {
        const result = runTool("taplo", ["fmt", "--check"], MONOREPO);
        expect(taploFindings(result.stderr)).toEqual([]);
        expect(result.status).toBe(0);
    });

    test("test_R11_toml_files_formatted_detects_violation", () => {
        const directory = tmp();
        writeFileSync(join(directory, "bad.toml"), "a    =   1\n[  b ]\nc=2\n");
        const config = join(directory, "taplo.toml");
        writeFileSync(config, "");
        // From the root, as the check itself runs: outside the monorepo the mise shim of taplo has no
        // version and exits 1 having formatted nothing, the shape of the failures in CI (a status, no
        // path). The empty configuration named here replaces the repository's, which would exclude it.
        const result = runTool(
            "taplo",
            ["fmt", "--check", "--config", config, join(directory, "bad.toml")],
            MONOREPO,
        );
        expect(result.status, result.stderr).not.toBe(0);
        expect(result.stderr).toContain("not properly formatted");
        expect(taploFindings(result.stderr), result.stderr).toEqual([
            join(directory, "bad.toml"),
        ]);
    });

    test("test_R12_spelling_checked", () => {
        const result = runTool("typos", ["--format", "json"], MONOREPO);
        expect(typosFindings(result.stdout)).toEqual([]);
        expect(result.status).toBe(0);
    });

    test("test_R12_spelling_checked_detects_violation", () => {
        const directory = tmp();
        const config = join(MONOREPO, "_typos.toml");
        const spelled = (
            file: string,
            text: string,
            withConfig: boolean,
        ): string[] => {
            writeFileSync(join(directory, file), text);
            const args = [
                "--format",
                "json",
                ...(withConfig ? ["--config", config] : []),
                join(directory, file),
            ];
            return typosFindings(runTool("typos", args, directory).stdout);
        };
        // Built from parts, so that this file itself passes the check it tests.
        const misspelt = ["rec", "ieve"].join("");
        expect(spelled("bad.md", `We ${misspelt} the list.\n`, false)).toEqual([
            `${join(directory, "bad.md")}:1: ${misspelt}`,
        ]);
        const verdict = runTool(
            "typos",
            [join(directory, "bad.md")],
            directory,
        );
        expect(verdict.status).not.toBe(0);
        // A quotation between guillemets is let through in a decision (a file named from a date); the
        // same misspelling outside it, or in another file, is not.
        const quote = ["«Irrevers", "ibile»"].join("");
        expect(
            spelled("2026-12-04-good.md", `Said: ${quote}.\n`, true),
        ).toEqual([]);
        expect(spelled("skill.md", `Said: ${quote}.\n`, true)).not.toEqual([]);
        expect(
            spelled("bad.md", `We ${misspelt} it, said ${quote}.\n`, true),
        ).not.toEqual([]);
    });
});

// ---- R13: code linted ----------------------------------------------------------------

const OXLINT_CONFIG = join(MONOREPO, ".oxlintrc.json");

describe("R13: TypeScript and shell code linted", () => {
    test("test_R13_code_linted", () => {
        const lint = runTool(
            "oxlint",
            [
                "--deny-warnings",
                "--format",
                "json",
                "-c",
                OXLINT_CONFIG,
                "shared",
            ],
            MONOREPO,
        );
        expect(oxlintFindings(lint.stdout)).toEqual([]);
        expect(lint.status).toBe(0);
        const format = runTool(
            "prettier",
            ["--list-different", "shared/core", "shared/tools"],
            MONOREPO,
        );
        expect(prettierFindings(format.stdout)).toEqual([]);
        expect(format.status).toBe(0);
        const scripts = shellScripts(
            "shared",
            monorepoFiles(MONOREPO),
            MONOREPO,
            (file) =>
                readFileSync(join(MONOREPO, file), "utf8").split("\n")[0] ?? "",
        );
        if (scripts.length > 0) {
            const shell = runTool(
                "shellcheck",
                ["--format=json", ...scripts],
                ROOT,
            );
            expect(shellcheckFindings(shell.stdout)).toEqual([]);
            expect(shell.status).toBe(0);
        }
    });

    test("test_R13_code_linted_detects_violation", () => {
        const directory = tmp();
        writeFileSync(join(directory, "unused.ts"), 'import { x } from "y";\n');
        const lint = runTool(
            "oxlint",
            [
                "--deny-warnings",
                "--format",
                "json",
                "-c",
                OXLINT_CONFIG,
                "unused.ts",
            ],
            directory,
        );
        expect(oxlintFindings(lint.stdout)).toEqual([
            "unused.ts: Identifier 'x' is imported but never used.",
        ]);
        expect(lint.status).not.toBe(0);
        writeFileSync(
            join(directory, "ugly.ts"),
            "export const x   =   [1,2 ,3];\n",
        );
        const format = runTool(
            "prettier",
            ["--list-different", "ugly.ts"],
            directory,
        );
        expect(prettierFindings(format.stdout)).toEqual(["ugly.ts"]);
        expect(format.status).not.toBe(0);
        const script = join(directory, "bad.sh");
        writeFileSync(
            script,
            '#!/usr/bin/env bash\nif [ $1 = "a" ]; then echo $1; fi\n',
        );
        chmodSync(script, 0o755);
        const shell = runTool(
            "shellcheck",
            ["--format=json", script],
            directory,
        );
        expect(shellcheckFindings(shell.stdout).length).toBeGreaterThan(0);
        expect(shell.status).not.toBe(0);
    });
});

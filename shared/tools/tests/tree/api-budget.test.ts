// The steps of a pull request's run that ask the GitHub API, against the budget CUE declares. Each companion
// mutates one real workflow of the tree.
import { readdirSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import { parseTomlText } from "../../../core/src/index.ts";
import { commandRunner } from "../../../core/src/process.ts";

import { fitness } from "../../../core/src/testing.ts";
import { ciApiBudget } from "../../../../.github/tools/src/generated/api-budget.ts";
import { apiBudgetFaults } from "../../src/lib/api-budget.ts";
import { changedCodeqlLanguages } from "../../src/lib/supply-chain.ts";

const WORKFLOWS = join(
    resolve(import.meta.dirname, "../../../.."),
    ".github",
    "workflows",
);

function tree(): Map<string, string> {
    return new Map(
        readdirSync(WORKFLOWS)
            .filter((name) => name.endsWith(".yml"))
            .toSorted()
            .map((name) => [name, readFileSync(join(WORKFLOWS, name), "utf8")]),
    );
}

function mutated(
    name: string,
    change: (text: string) => string,
): Map<string, string> {
    const real = tree();
    const text = real.get(name) ?? "";
    const changed = change(text);
    if (changed === text)
        throw new Error(`the mutation of ${name} changed nothing`);
    return new Map([...real, [name, changed]]);
}

const titleStep = `      - uses: ${ciApiBudget.actions.find((a) => a.startsWith("actions/labeler@")) ?? ""}\n`;

fitness("aPullRequestRunStaysWithinItsApiBudget", {
    check: (input: Map<string, string>) =>
        apiBudgetFaults(input, ciApiBudget).map((fault) =>
            fault
                .replace(
                    /^a pull request run has \d+ steps/,
                    "a pull request run has N steps",
                )
                .replace(/ \(.*?\); cut/, " (…); cut"),
        ),
    conforming: tree(),
    violating: {
        input: mutated("pull-request.yml", (text) =>
            text.replace(
                "    steps:\n",
                `    steps:\n${titleStep.repeat(ciApiBudget.budget + 1)}`,
            ),
        ),
        violations: [
            `a pull request run has N steps that ask the GitHub API, more than the budget of ${String(ciApiBudget.budget)} (…); cut a step or its matrix, or gate it on the files it reads, in .github/pipeline`,
        ],
    },
});

test("a workflow a pull request starts that does not cancel its run in progress is named", () => {
    const faults = apiBudgetFaults(
        mutated("codeql.yml", (text) =>
            text.replace(
                /concurrency:\n  group: .*\n  cancel-in-progress: .*\n/,
                "",
            ),
        ),
        ciApiBudget,
    );
    expect(faults).toEqual([
        "codeql.yml: a new push does not cancel the run in progress of a pull request; give it a concurrency with cancel-in-progress",
    ]);
});

test("CodeQL analyses the languages of the files a change touches", () => {
    const all = ["actions", "javascript-typescript"];
    expect(changedCodeqlLanguages(all, ["docs/a.md"])).toEqual([]);
    expect(changedCodeqlLanguages(all, ["a/b.ts", "README.md"])).toEqual([
        "javascript-typescript",
    ]);
    expect(changedCodeqlLanguages(all, [".github/workflows/ci.yml"])).toEqual([
        "actions",
    ]);
    expect(
        changedCodeqlLanguages(all, [".github/workflows/codeql.yml"]),
    ).toEqual(all);
    expect(changedCodeqlLanguages(all, "unknown")).toEqual(all);
    expect(changedCodeqlLanguages(all, ["third_party/x/a.ts"])).toEqual([]);
});

test("a token behind an input costs only the callers that set the input", () => {
    const texts = (ask: boolean): Map<string, string> =>
        new Map([
            [
                "ci.yml",
                `on: {pull_request: {}}\nconcurrency: {group: ci, cancel-in-progress: true}\njobs:\n  a:\n    uses: ./.github/workflows/check.yml\n    with: {read-token: ${String(ask)}}\n`,
            ],
            [
                "check.yml",
                "on: {workflow_call: {}}\njobs:\n  c:\n    steps:\n      - env:\n          GITHUB_TOKEN: ${{ inputs.read-token && github.token || '' }}\n",
            ],
        ]);
    const nothing = { actions: [], budget: 0 };
    expect(apiBudgetFaults(texts(false), nothing)).toEqual([]);
    expect(apiBudgetFaults(texts(true), nothing)).toHaveLength(1);
});

test("a check that reads nothing hands its task no empty token", () => {
    const file = join(WORKFLOWS, "../../mise-tasks/ci/run.toml");
    const [first] = (
        parseTomlText(file, readFileSync(file, "utf8")) as {
            "ci:run": { run: string[] };
        }
    )["ci:run"].run;
    // `mise` is a shell function here: it says whether the task it was asked to run sees the variable.
    const seen = (token: string): string =>
        commandRunner.run(
            "sh",
            [
                "-c",
                `mise() { echo "\${GITHUB_TOKEN-unset}"; }; RUNNER_TEMP=/dev; ${String(first).replace(/> "\$RUNNER_TEMP\/task-output\.txt".*$/, "")}`,
            ],
            { env: { PATH: process.env["PATH"], GITHUB_TOKEN: token } },
        ).stdout.trim();
    expect(seen("")).toBe("unset");
    expect(seen("t")).toBe("t");
});

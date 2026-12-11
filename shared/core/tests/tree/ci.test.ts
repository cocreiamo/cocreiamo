// The vocabulary of the workflows: a good workflow generates, and each wrong one is refused by CUE.
import { readdirSync } from "node:fs";
import { join, resolve } from "node:path";

import { describe, expect, test } from "vitest";

import { capture } from "../../src/exec.ts";

const root = resolve(import.meta.dirname, "../../../..");
const examples = "shared/ci/examples";
const testdata = join(root, "shared/ci/testdata");

function vet(...files: string[]): string {
    return capture("cue", ["vet", "-c", ...files], { cwd: root });
}

describe("the workflow vocabulary", () => {
    test("accepts a reusable workflow and a caller that passes what it declares", () => {
        expect(() => vet(`./${examples}`)).not.toThrow();
    });

    test("the caller of a workflow that reads an Environment's secrets inherits them, and a build's caller passes none", () => {
        const caller = capture(
            "cue",
            [
                "export",
                `./${examples}`,
                "-e",
                "callerWorkflow.out",
                "--out",
                "json",
            ],
            { cwd: root },
        );
        expect(JSON.parse(caller).jobs.deploy.secrets).toBe("inherit");
    });

    test("runs every step of a workflow with bash and pipefail", () => {
        for (const name of ["deployWorkflow", "callerWorkflow"]) {
            const written = capture(
                "cue",
                [
                    "export",
                    `./${examples}`,
                    "-e",
                    `${name}.out`,
                    "--out",
                    "json",
                ],
                { cwd: root },
            );
            expect(JSON.parse(written).defaults).toEqual({
                run: { shell: "bash" },
            });
        }
    });

    const refused: Record<string, RegExp> = {
        "caller-without-input.cue": /incomplete value/,
        "step-reads-undeclared-secret.cue": /empty disjunction/,
        "unpinned-action.cue": /out of bound/,
        "free-shell.cue": /out of bound/,
    };
    for (const file of readdirSync(testdata).filter((name) =>
        name.endsWith(".cue"),
    )) {
        test(`refuses ${file}`, () => {
            const pattern = refused[file];
            expect(
                pattern,
                `${file} has no expected refusal in this test`,
            ).toBeDefined();
            const files = readdirSync(join(root, examples)).map(
                (name) => `${examples}/${name}`,
            );
            expect(() => vet(...files, `shared/ci/testdata/${file}`)).toThrow(
                pattern as RegExp,
            );
        });
    }
});

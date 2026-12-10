// The drift record: the command that writes it, run with the platform's command line replaced by a stand-in.
import { mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";

import { driftReport } from "../../src/pipeline/drift-report.ts";
import { fake, tree, variant } from "./support.ts";

function run() {
    const root = tree();
    const cwd = join(root, "tree");
    mkdirSync(cwd);
    const output = join(root, "output");
    writeFileSync(join(root, "summary.md"), "### Plan\n\n**dns**: no change\n");
    const f = fake({
        root: cwd,
        env: { GITHUB_OUTPUT: output },
        respond: (call) =>
            call.program === "git" ? { status: 128 } : undefined,
    });
    return {
        f,
        cwd,
        output,
        done: () =>
            driftReport(f.context, [join(root, "summary.md"), "https://run/1"]),
    };
}

/** The calls the command made: it only reads. The pull request is opened or updated, signed, by the action that follows it in the workflow. */
export function driftCallsFaults(calls: readonly string[]): string[] {
    const faults: string[] = [];
    if (calls.some((c) => /^gh pr (create|comment|edit)/.test(c)))
        faults.push("a pull request is written by the task");
    if (
        calls.some(
            (c) =>
                c.includes("-X ") || c.includes("--input") || c.includes("-f "),
        )
    )
        faults.push("the platform is written through its API by the task");
    if (calls.some((c) => c.includes(" issue") || c.includes("/issues")))
        faults.push("an issue is used");
    return faults;
}

const outputs = (file: string): Record<string, string> =>
    Object.fromEntries(
        readFileSync(file, "utf8")
            .split("\n")
            .filter((l) => l !== "")
            .map((l) => [
                l.slice(0, l.indexOf("=")),
                l.slice(l.indexOf("=") + 1),
            ]),
    );

variant(
    "test_drift_reported_in_one_pull_request",
    async () => {
        const first = run();
        expect(await first.done()).toBe(0);
        expect(
            first.f.calls.map((c) => c.line).filter((c) => c.startsWith("gh")),
        ).toEqual([]);
        expect(driftCallsFaults(first.f.calls.map((c) => c.line))).toEqual([]);
        const out = outputs(first.output);
        const [name] = readdirSync(join(first.cwd, "work"));
        expect(out["record"]).toBe(`work/${name}`);
        expect(out["day"]).toBe("2026-12-09");
        const text = readFileSync(join(first.cwd, "work", name ?? ""), "utf8");
        expect(text).toContain("type: problem-report");
        expect(text).toContain("**dns**: no change");
        expect(text.trimEnd().split("\n").at(-1)).toMatch(/^- /);
        expect(readdirSync(join(first.cwd, "work"))).not.toContain("INDEX.md");
    },
    () => {
        expect(
            driftCallsFaults(["gh pr create --title t"]).length,
        ).toBeGreaterThan(0);
        expect(
            driftCallsFaults(["gh pr comment 7 --body x"]).length,
        ).toBeGreaterThan(0);
        expect(
            driftCallsFaults(["gh api -X PUT repos/x/y/contents/work/a.md"])
                .length,
        ).toBeGreaterThan(0);
        expect(driftCallsFaults(["gh issue create"]).length).toBeGreaterThan(0);
        expect(driftCallsFaults(["gh pr list --state open"])).toEqual([]);
    },
);

// The drift record: the command that writes it, run with the platform's command line replaced by a stand-in.
import { mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";

import {
    driftReport,
    logOf,
    openDrift,
} from "../../src/pipeline/drift-report.ts";
import { fake, tree, variant } from "./support.ts";

const OLD_RECORD = Buffer.from("---\n\n# X\n\n## Log\n\n- old\n").toString(
    "base64",
);

function run(openPr: string) {
    const root = tree();
    const cwd = join(root, "tree");
    mkdirSync(cwd);
    const output = join(root, "output");
    writeFileSync(join(root, "summary.md"), "### Plan\n\n**dns**: no change\n");
    const f = fake({
        root: cwd,
        env: { GITHUB_REPOSITORY: "x/y", GITHUB_OUTPUT: output },
        respond: (call) => {
            if (call.program === "git") return { status: 128 };
            if (call.line.startsWith("gh pr list")) return { stdout: openPr };
            if (call.line.includes("--jq .content"))
                return { stdout: OLD_RECORD };
            return undefined;
        },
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
        const first = run("");
        expect(await first.done()).toBe(0);
        expect(driftCallsFaults(first.f.calls.map((c) => c.line))).toEqual([]);
        const out = outputs(first.output);
        expect(out["branch"]).toBe("drift/2026-12-09");
        expect(out["number"]).toBe("");
        const [name] = readdirSync(join(first.cwd, "work"));
        expect(out["record"]).toBe(`work/${name}`);
        const text = readFileSync(join(first.cwd, "work", name ?? ""), "utf8");
        expect(text).toContain("type: problem-report");
        expect(text).toContain("**dns**: no change");
        expect(text.trimEnd().split("\n").at(-1)).toMatch(/^- /);
        expect(readdirSync(join(first.cwd, "work"))).not.toContain("INDEX.md");

        // While a pull request of a drift is open, its branch and record are the ones written: the
        // action updates it, no second one is opened.
        const second = run(
            '[{"number": 7, "headRefName": "drift/2026-12-01"}]',
        );
        expect(await second.done()).toBe(0);
        expect(driftCallsFaults(second.f.calls.map((c) => c.line))).toEqual([]);
        const again = outputs(second.output);
        expect(again["branch"]).toBe("drift/2026-12-01");
        expect(again["number"]).toBe("7");
        const record = readFileSync(
            join(
                second.cwd,
                "work",
                "2026-12-01-drift-the-resources-differ-from-the-code.md",
            ),
            "utf8",
        );
        expect(record).toContain("- old\n- 2026-12-09T10:20Z");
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

variant(
    "test_the_log_of_the_record_keeps_the_earlier_days",
    () => {
        expect(logOf("a\n\n## Log\n\n- one\n- two\n")).toBe("- one\n- two");
        expect(
            openDrift(
                '[{"number":1,"headRefName":"feat/x"},{"number":2,"headRefName":"drift/d"}]',
            )?.number,
        ).toBe(2);
    },
    () => {
        expect(logOf("no log here")).toBe("");
        expect(openDrift('[{"number":1,"headRefName":"feat/x"}]')).toBeNull();
        expect(openDrift("")).toBeNull();
    },
);

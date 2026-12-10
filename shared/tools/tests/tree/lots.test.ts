// The lots of parallel work: templates, close comment, findings, and the status of the open pull
// requests (skills/running-a-lot/SKILL.md, skills/judging-a-lot/SKILL.md). Each companion feeds the
// logic of src/lib/lots.ts a deliberately wrong input.
import {
    cpSync,
    mkdirSync,
    mkdtempSync,
    readFileSync,
    rmSync,
    unlinkSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { describe, expect, test } from "vitest";

import {
    COVERAGE_LINE,
    FLOW,
    FLOW_POINTERS,
    LIMITS,
    PROOF_CONTEXT,
    TEMPLATES,
    VERDICT_CONTEXT,
    capacityFaults,
    checkRepository,
    closeCommentFaults,
    costTotals,
    exampleFindings,
    findingFaults,
    flowFaults,
    flowRepositoryFaults,
    prState,
    sharedFiles,
    statusRows,
    templateFaults,
    verdictFaults,
    type PullRequest,
    type RollupEntry,
} from "../../../core/src/lots.ts";

const ROOT = resolve(import.meta.dirname, "../../..");
const template = (name: string): string =>
    readFileSync(join(ROOT, "references/templates", name), "utf8");

describe("lot templates carry the required fields", () => {
    test("test_lot_templates_carry_required_fields", () => {
        const { faults } = checkRepository(ROOT);
        expect(faults).toEqual([]);
    });

    test("test_lot_templates_carry_required_fields_detects_violation", () => {
        const brief = template("brief.md");
        const headings = TEMPLATES["references/templates/brief.md"] ?? [];
        expect(templateFaults("brief", brief, headings)).toEqual([]);
        expect(
            templateFaults(
                "brief",
                brief.replaceAll("## Owned paths", ""),
                headings,
            ),
        ).not.toEqual([]);
        expect(
            templateFaults(
                "brief",
                brief.replace("## Effort and stop", "## Size"),
                headings,
            ),
        ).not.toEqual([]);
        const body = template("lot-pull-request.md");
        const prHeadings =
            TEMPLATES["references/templates/lot-pull-request.md"] ?? [];
        expect(templateFaults("pr", body, prHeadings, COVERAGE_LINE)).toEqual(
            [],
        );
        expect(
            templateFaults(
                "pr",
                body.replace(COVERAGE_LINE, "Coverage: none"),
                prHeadings,
                COVERAGE_LINE,
            ),
        ).not.toEqual([]);
        expect(verdictFaults(template("judge-review.md"))).toEqual([]);
        expect(verdictFaults("Verdict context: other\n")).not.toEqual([]);
        for (const name of FLOW_POINTERS) {
            const pointing = readFileSync(join(ROOT, name), "utf8");
            expect(flowFaults(name, pointing)).toEqual([]);
            expect(
                flowFaults(
                    name,
                    pointing.replaceAll(FLOW, "skills/other/SKILL.md"),
                ),
            ).not.toEqual([]);
        }
        const tmp = mkdtempSync(join(tmpdir(), "lots-tree-"));
        try {
            const carried = join(tmp, "carried");
            for (const name of [FLOW, ...FLOW_POINTERS]) {
                mkdirSync(dirname(join(carried, name)), { recursive: true });
                cpSync(join(ROOT, name), join(carried, name));
            }
            expect(flowRepositoryFaults(carried)).toEqual([]);
            expect(flowRepositoryFaults(join(tmp, "carries-none"))).toEqual([]);
            unlinkSync(join(carried, "roles/reviewer.md"));
            expect(
                flowRepositoryFaults(carried).some((f) =>
                    f.includes("reviewer.md: missing"),
                ),
            ).toBe(true);
            unlinkSync(join(carried, FLOW));
            expect(
                flowRepositoryFaults(carried).some((f) =>
                    f.includes("lead nowhere"),
                ),
            ).toBe(true);
            mkdirSync(join(tmp, "references/templates"), { recursive: true });
            writeFileSync(
                join(tmp, "references/templates/brief.md"),
                brief.replace("## Effort and stop", ""),
            );
            const { faults } = checkRepository(tmp);
            expect(faults).toContain(
                "references/templates/brief.md: add the heading '## Effort and stop'",
            );
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});

describe("the close comment of a lot is well formed", () => {
    test("test_lot_close_comment_well_formed", () => {
        expect(closeCommentFaults(template("lot-close-comment.md"))).toEqual(
            [],
        );
        expect(costTotals([template("lot-close-comment.md")]).lots).toBe(1);
    });

    test("test_lot_close_comment_well_formed_detects_violation", () => {
        const good = template("lot-close-comment.md");
        expect(closeCommentFaults("no block")).not.toEqual([]);
        expect(
            closeCommentFaults(good.replace("rework_rounds: 0\n", "")),
        ).not.toEqual([]);
        expect(
            closeCommentFaults(
                good.replace("rework_rounds: 0", "rework_rounds: many"),
            ),
        ).not.toEqual([]);
        expect(
            closeCommentFaults(
                good.replace("rework_rounds: 0", "rework_rounds: 0\nnote: 1"),
            ),
        ).not.toEqual([]);
        expect(
            closeCommentFaults(
                good.replace("tokens_judge: 0", "tokens_judge: /home/x"),
            ),
        ).not.toEqual([]);
        const totals = costTotals([
            good.replace("rework_rounds: 0", "rework_rounds: 2"),
            good.replace("rework_rounds: 0", "rework_rounds: 2"),
            "bad",
        ]);
        expect([
            totals.lots,
            totals.not_well_formed,
            totals["rework_rounds"],
        ]).toEqual([2, 1, 4]);
    });
});

describe("findings carry type, location and scenario", () => {
    test("test_findings_carry_type_location_and_scenario", () => {
        const examples = exampleFindings(template("judge-review.md"));
        expect(examples).toHaveLength(3);
        expect(examples.flatMap(findingFaults)).toEqual([]);
    });

    test("test_findings_carry_type_location_and_scenario_detects_violation", () => {
        expect(
            findingFaults(
                "blocking a/b.py:3 the check passes when the input is empty",
            ),
        ).toEqual([]);
        expect(findingFaults("maybe a/b.py:3 when empty")).not.toEqual([]);
        expect(
            findingFaults("blocking a/b.py the check passes when empty"),
        ).not.toEqual([]);
        expect(findingFaults("blocking a/b.py:3 this is wrong")).not.toEqual(
            [],
        );
        expect(findingFaults("note a/b.py:3")).not.toEqual([]);
    });
});

function pr(
    number: number,
    options: {
        base?: string;
        draft?: boolean;
        files?: string[];
        rollup?: RollupEntry[];
    } = {},
): PullRequest {
    return {
        number,
        isDraft: options.draft ?? false,
        baseRefName: options.base ?? "main",
        files: options.files ?? [],
        statusCheckRollup: options.rollup ?? [],
    };
}

const PASSING: RollupEntry = {
    name: "reuse",
    conclusion: "SUCCESS",
    status: "COMPLETED",
};
const FAILING: RollupEntry = {
    name: "check",
    conclusion: "FAILURE",
    status: "COMPLETED",
    detailsUrl: "https://example.test/1",
};
const verdict = (state: string): RollupEntry => ({
    context: VERDICT_CONTEXT,
    state,
});

describe("the status of the lots lists failing checks", () => {
    test("test_lots_status_lists_failing_checks", () => {
        expect(statusRows([pr(7, { rollup: [PASSING] })])).toEqual([
            [7, "ready", "main", "1 pass, 0 pending, 0 fail", "", "none"],
        ]);
    });

    test("test_lots_status_lists_failing_checks_detects_violation", () => {
        expect(
            statusRows([
                pr(7, { rollup: [FAILING, PASSING, verdict("FAILURE")] }),
            ]),
        ).toEqual([
            [
                7,
                "findings",
                "main",
                "1 pass, 0 pending, 1 fail",
                "check https://example.test/1",
                "failure",
            ],
        ]);
        const states = {
            draft: pr(1, { draft: true }),
            ready: pr(2),
            "in-review": pr(3, { rollup: [verdict("PENDING")] }),
            findings: pr(4, { rollup: [verdict("FAILURE")] }),
            approved: pr(5, { rollup: [verdict("SUCCESS")] }),
        };
        expect(
            Object.fromEntries(
                Object.entries(states).map(([n, p]) => [n, prState(p)]),
            ),
        ).toEqual({
            draft: "draft",
            ready: "ready",
            "in-review": "in-review",
            findings: "findings",
            approved: "approved",
        });
        const proof: RollupEntry = { context: PROOF_CONTEXT, state: "FAILURE" };
        const counted = statusRows([
            pr(9, { rollup: [PASSING, proof, verdict("PENDING")] }),
        ]);
        expect(counted[0]?.slice(3, 5), "proof is no check").toEqual([
            "1 pass, 0 pending, 0 fail",
            "",
        ]);
        expect(statusRows([pr(9, { rollup: [PASSING] })])[0]?.[5]).toBe("none");
        expect(prState(pr(9, { rollup: [PASSING] }))).toBe("ready");
    });
});

describe("open lots do not change the same file", () => {
    test("test_open_lots_do_not_change_the_same_file", () => {
        expect(
            sharedFiles([pr(1, { files: ["a"] }), pr(2, { files: ["b"] })]),
        ).toEqual([]);
    });

    test("test_open_lots_do_not_change_the_same_file_detects_violation", () => {
        const one = pr(1, { files: ["a", "b"] });
        const two = pr(2, { files: ["b", "c"] });
        expect(sharedFiles([one, two])).toEqual([[1, 2, "b"]]);
        expect(
            sharedFiles([one, pr(3, { base: "wave", files: ["b"] })]),
        ).toEqual([]);
    });
});

describe("lots ready and not merged stay within the limit", () => {
    test("test_lots_ready_not_merged_within_limit", () => {
        const model = readFileSync(
            join(ROOT, "requirements/lots-ready-not-merged-within-limit.sysml"),
            "utf8",
        );
        const declared =
            /attribute maxReadyNotMerged : ScalarValues::Integer = (\d+);/.exec(
                model,
            );
        expect(Number(declared?.[1])).toBe(LIMITS.maxReadyNotMerged);
        expect(capacityFaults([pr(1, { draft: true }), pr(2)])).toEqual([]);
    });

    test("test_lots_ready_not_merged_within_limit_detects_violation", () => {
        const limits = { maxReadyNotMerged: 1 };
        expect(capacityFaults([pr(1, { draft: true }), pr(2)], limits)).toEqual(
            [],
        );
        const drafts = Array.from({ length: 39 }, (_, n) =>
            pr(n + 1, { draft: true }),
        );
        expect(
            capacityFaults(drafts, limits),
            "lots being written have no ceiling",
        ).toEqual([]);
        const waiting = capacityFaults([pr(1), pr(2)], limits);
        expect(waiting[0]).toContain("judge, fix and merge before launching");
    });
});

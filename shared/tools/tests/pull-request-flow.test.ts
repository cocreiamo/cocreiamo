import { describe, expect, test } from "vitest";

import { facts } from "../../core/src/index.ts";
import { fitness } from "../../core/src/testing.ts";
import {
    landedAt,
    type OpenPullRequest,
    parseOpenPullRequests,
    stackFault,
    wipFault,
} from "../src/lib/pull-request-flow.ts";

const AGENT = `A change.\n\n🤖 ${facts.pullRequestFlow.agentMarker}(https://claude.com/claude-code)`;
const flow = { ...facts.pullRequestFlow, agentWipLimit: 2 };
// The check landed between pull request 4 and pull request 5 (`pr` opens #n at 10:0n).
const LANDED = "2026-12-11T10:04:30Z";

const pr = (number: number, body = AGENT): OpenPullRequest => ({
    number,
    createdAt: `2026-12-11T10:0${number}:00Z`,
    body,
    baseRefName: "main",
});

fitness("pullRequestsTargetTheDefaultBranch", {
    check: (bases: readonly string[]) =>
        bases.flatMap((base, i) => {
            const fault = stackFault(i + 1, base, facts.pullRequestFlow);
            return fault === null ? [] : [fault.split(":")[0] ?? ""];
        }),
    conforming: ["main", "main"],
    violating: {
        input: ["main", "feat/typed-migration"],
        violations: ["#2 targets feat/typed-migration, not main"],
    },
});

fitness("agentPullRequestsStayWithinTheLimitOfWorkInProgress", {
    check: (open: readonly OpenPullRequest[]) =>
        open.flatMap((p) => {
            const fault = wipFault(p.number, open, flow, LANDED);
            return fault === null ? [] : [p.number];
        }),
    // Four of the agents opened before the check landed, and one of a person after it: none is held
    // back, so the check never blocks the cleanup of what it found open.
    conforming: [pr(1), pr(2), pr(3), pr(4), pr(6, "A change by hand.")],
    violating: {
        // The two opened after it, each with two or more of the agents open before it, are held back;
        // the work already under way is not, and a pull request never counts itself.
        input: [pr(6), pr(1), pr(2), pr(5), pr(7, "A change by hand.")],
        violations: [6, 5],
    },
});

describe("the limit of work in progress", () => {
    test("binds nothing while the check has not landed", () => {
        expect(wipFault(6, [pr(1), pr(2), pr(6)], flow, null)).toBeNull();
    });
    test("passes a pull request opened after it within the limit", () => {
        expect(wipFault(5, [pr(1), pr(5), pr(6)], flow, LANDED)).toBeNull();
    });
    test("passes a pull request opened after it at the limit when one ahead is by hand", () => {
        expect(
            wipFault(5, [pr(1), pr(2, "By hand."), pr(5)], flow, LANDED),
        ).toBeNull();
    });
    test("names the pull requests ahead and the limit", () => {
        expect(wipFault(5, [pr(2), pr(1), pr(5)], flow, LANDED)).toBe(
            "#5 was opened while 2 pull requests of the agents were open, at or beyond the limit of 2 (shared/facts/flow.cue): land or close one of #1, #2 first; this check passes again when it is within the limit",
        );
    });
    test("binds a pull request opened at the moment the check landed", () => {
        const atLanding = { ...pr(5), createdAt: LANDED };
        expect(
            wipFault(5, [pr(1), pr(2), atLanding], flow, LANDED),
        ).not.toBeNull();
    });
});

describe("when the check landed", () => {
    test("is the oldest commit that touched it", () => {
        expect(
            landedAt(
                "2026-12-12T09:00:00Z\n2026-12-11T10:04:30Z\n\n2026-12-13T08:00:00Z\n",
            ),
        ).toBe("2026-12-11T10:04:30Z");
    });
    test("is written in UTC whatever the offset git prints", () => {
        expect(
            landedAt("2026-12-11T10:04:30+01:00\n2026-12-11T09:30:00Z\n"),
        ).toBe("2026-12-11T09:04:30Z");
    });
    test("is null when no commit of the default branch touched it", () => {
        expect(landedAt("")).toBeNull();
        expect(landedAt("\n")).toBeNull();
    });
});

describe("the answer of gh pr list", () => {
    test("is read into open pull requests", () => {
        expect(parseOpenPullRequests([pr(1)])).toEqual([pr(1)]);
    });
    test("fails with the field that is wrong", () => {
        expect(() =>
            parseOpenPullRequests([{ ...pr(1), baseRefName: 3 }]),
        ).toThrow(/\[0\]\.baseRefName/);
        expect(() => parseOpenPullRequests({})).toThrow(/is not a list/);
    });
});

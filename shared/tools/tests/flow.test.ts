import { describe, expect, test } from "vitest";

import { facts } from "../../core/src/index.ts";
import { fitness } from "../../core/src/testing.ts";
import {
    type OpenPullRequest,
    parseOpenPullRequests,
    stackFault,
    wipFault,
} from "../src/lib/flow.ts";

const AGENT = `A change.\n\n🤖 ${facts.flow.agentMarker}(https://claude.com/claude-code)`;
const flow = { ...facts.flow, agentWipLimit: 2 };

const pr = (number: number, body = AGENT): OpenPullRequest => ({
    number,
    createdAt: `2026-12-11T10:0${number}:00Z`,
    body,
    baseRefName: "main",
});

fitness("pullRequestsTargetTheDefaultBranch", {
    check: (bases: readonly string[]) =>
        bases.flatMap((base, i) => {
            const fault = stackFault(i + 1, base, facts.flow);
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
            const fault = wipFault(p.number, open, flow);
            return fault === null ? [] : [p.number];
        }),
    // Two of the agents and one of a person: within the limit of two.
    conforming: [pr(1), pr(2), pr(3, "A change by hand.")],
    violating: {
        // The newest pull request of an agent is held back, never the work already under way.
        input: [pr(3), pr(1), pr(2), pr(4, "A change by hand.")],
        violations: [3],
    },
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

import { describe, expect, test } from "vitest";

import { LIGHTHOUSE_VERSION, lighthouseArguments, lighthouseWarmArguments } from "../src/lighthouse.ts";

describe("lighthouse", () => {
    test("test_site_budgets_run_by_the_pinned_tool", () => {
        const tool = `@lhci/cli@${LIGHTHOUSE_VERSION}`;
        expect(lighthouseArguments("dist")).toEqual(["--yes", tool, "autorun", "--collect.staticDistDir=dist", "--collect.numberOfRuns=1"]);
        expect(lighthouseArguments("dist", 3)).toContain("--collect.numberOfRuns=3");
        for (const runs of [0, -1, 1.5, Number.NaN]) expect(() => lighthouseArguments("dist", runs)).toThrow(/whole number/);
        expect(lighthouseWarmArguments()).toEqual(["--yes", tool, "--version"]);
    });
});

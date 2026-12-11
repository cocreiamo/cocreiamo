import { describe, expect, test } from "vitest";

import { LIGHTHOUSE_VERSION, lighthouseArguments, lighthouseWarmArguments } from "../src/lighthouse.ts";

describe("lighthouse", () => {
    test("test_one_run_over_the_folder_unless_more_are_asked", () => {
        const tool = `@lhci/cli@${LIGHTHOUSE_VERSION}`;
        expect(lighthouseArguments("dist")).toEqual(["--yes", tool, "autorun", "--collect.staticDistDir=dist", "--collect.numberOfRuns=1"]);
        expect(lighthouseArguments("dist", 3)).toContain("--collect.numberOfRuns=3");
    });

    test("test_runs_that_are_not_a_whole_number_of_one_or_more_are_refused", () => {
        for (const runs of [0, -1, 1.5, Number.NaN]) expect(() => lighthouseArguments("dist", runs)).toThrow(/whole number/);
    });

    test("test_warming_only_downloads_the_pinned_tool", () => {
        expect(lighthouseWarmArguments()).toEqual(["--yes", `@lhci/cli@${LIGHTHOUSE_VERSION}`, "--version"]);
    });
});

import { describe, expect, test } from "vitest";

import { LIGHTHOUSE_VERSION, lighthouseArguments, lighthouseWarmArguments } from "../src/lighthouse.ts";

describe("what the typed command asks of Lighthouse", () => {
    test("lighthouse runs once, on the folder, with the pinned version", () => {
        const args = lighthouseArguments("_site");
        expect(args.slice(0, 2)).toEqual(["--yes", `@lhci/cli@${LIGHTHOUSE_VERSION}`]);
        expect(args).toContain("autorun");
        expect(args).toContain("--collect.staticDistDir=_site");
        expect(args).toContain("--collect.numberOfRuns=1");
    });

    test("lighthouse takes the number of runs when a caller asks for it", () => {
        expect(lighthouseArguments("_site", 3)).toContain("--collect.numberOfRuns=3");
        expect(() => lighthouseArguments("_site", 0)).toThrow(/runs/);
        expect(() => lighthouseArguments("_site", 1.5)).toThrow(/runs/);
    });

    test("warming downloads the same pinned version and runs nothing", () => {
        expect(lighthouseWarmArguments()).toEqual(["--yes", `@lhci/cli@${LIGHTHOUSE_VERSION}`, "--version"]);
    });
});

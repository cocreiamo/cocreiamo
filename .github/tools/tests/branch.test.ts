import { describe, expect, test } from "vitest";

import { openBranch, periodName } from "../src/pull-request-branch.ts";

describe("the name of a period", () => {
    test("is the day, the ISO week or the month in UTC", () => {
        const date = new Date("2026-12-09T23:30:00Z");
        expect(periodName("day", date)).toBe("20261209");
        expect(periodName("month", date)).toBe("2026-12");
        expect(periodName("week", date)).toBe("2026-W50");
    });

    test("puts the first days of January in the last week of the year before when the ISO week says so (the companion)", () => {
        expect(periodName("week", new Date("2027-01-01T10:00:00Z"))).toBe(
            "2026-W53",
        );
        expect(periodName("week", new Date("2024-12-30T10:00:00Z"))).toBe(
            "2025-W01",
        );
    });
});

describe("the open pull request of a scheduled workflow", () => {
    test("is the first head that starts with the prefix", () => {
        expect(
            openBranch(["feat/x", "due/scan-1", "due/scan-2"], "due/scan-"),
        ).toBe("due/scan-1");
    });

    test("is none when no head starts with it (the companion)", () => {
        expect(openBranch(["feat/x"], "due/scan-")).toBe("");
    });
});

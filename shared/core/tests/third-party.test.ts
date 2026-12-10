import { describe, expect, test } from "vitest";

import { missingMetadata } from "../src/checks/third-party.ts";

describe("third_party: every folder carries its METADATA.toml", () => {
    test("a tree where every folder has it reports nothing", () => {
        expect(
            missingMetadata(["third_party/a", "third_party/b"], () => true),
        ).toEqual([]);
    });

    test("a folder without it is reported by name (the companion that feeds the check a violation)", () => {
        expect(
            missingMetadata(
                ["third_party/a", "third_party/b"],
                (folder) => folder === "third_party/a",
            ),
        ).toEqual([
            {
                folder: "third_party/b",
                message: "third_party/b: has no METADATA.toml",
            },
        ]);
    });
});

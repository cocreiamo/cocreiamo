import { describe, expect, test } from "vitest";

import { handWrittenNames, sharedNames } from "../src/names/hand-written.ts";

describe("the names written once", () => {
    test("the shared names are the Environments, the secrets and the buckets of the facts", () => {
        expect(sharedNames()).toContain("deploy-sites");
        expect(sharedNames()).toContain("CLOUDFLARE_API_TOKEN");
        expect(sharedNames()).toContain("site-cocreiamo-www");
    });

    test("test_names_come_from_the_facts", () => {
        const unit = {
            "x/main.tf": 'environment = local.env["updates"].name\n',
        };
        expect(handWrittenNames(unit)).toEqual([]);
    });

    test("test_names_come_from_the_facts_detects_violation", () => {
        const unit = {
            "x/main.tf":
                '# a comment says "deploy-sites"\nenvironment = "deploy-sites"\n',
        };
        expect(handWrittenNames(unit)).toEqual([
            { file: "x/main.tf", line: 2, name: "deploy-sites" },
        ]);
    });
});

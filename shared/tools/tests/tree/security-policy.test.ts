import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import {
    POLICY_PATHSPECS,
    policiesFaults,
    policyFaults,
    type Policy,
} from "../../src/lib/security-policy.ts";
import { trackedText } from "../../src/lib/tracked-text.ts";
import { MONOREPO } from "../helpers/tree-roots.ts";

const found: Policy[] = trackedText(MONOREPO, POLICY_PATHSPECS);
const real = readFileSync(join(MONOREPO, "SECURITY.md"), "utf8");

const fails = (text: string): string[] => policyFaults({ name: "a.md", text });

describe("security policies", () => {
    test("the monorepo has its own SECURITY.md", () => {
        expect(found.map((policy) => policy.name)).toContain("SECURITY.md");
    });

    test("each way a policy can fail is found", () => {
        expect(fails(real)).toEqual([]);
        expect(
            fails(
                real
                    .replaceAll("privately", "")
                    .replaceAll("private vulnerability reporting", "reporting"),
            ),
        ).not.toEqual([]);
        expect(
            fails(real.replaceAll("within 7 days", "within 30 days")),
        ).not.toEqual([]);
        expect(
            fails(real.replaceAll("acknowledgement within 7 days", "reply")),
        ).not.toEqual([]);
    });
});

fitness("everySecurityPolicyNamesPrivateReporting", {
    check: policiesFaults,
    conforming: found,
    violating: {
        input: [{ name: "a.md", text: "write to us" }],
        violations: [
            "a.md: names no private reporting",
            "a.md: states no acknowledgement within 7 days",
        ],
    },
});

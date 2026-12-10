// The apply applies only the saved plans of the listed units, as they were approved; it never plans again (ADR-0007).
import { existsSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";
import { fitness } from "../../../../shared/core/src/testing.ts";

import { apply, unitFault } from "../../src/pipeline/apply.ts";
import { fake, variant } from "./support.ts";

function applyTree(
    units: string[],
    options: {
        plan?: boolean;
        hcl?: boolean;
        respond?: (line: string) => number;
    } = {},
) {
    const { plan = true, hcl = true } = options;
    const f = fake({
        respond: (call) =>
            call.program === "terragrunt" && options.respond
                ? { status: options.respond(call.line) }
                : undefined,
    });
    f.write(
        ".cache/pipeline/artifact/units",
        units.map((u) => `${u}\n`).join(""),
    );
    for (const unit of units) {
        if (hcl) f.write(`${unit}/terragrunt.hcl`);
        if (plan)
            f.write(
                `.cache/pipeline/artifact/plans/${unit}/tfplan.tfplan`,
                "plan",
            );
    }
    return f;
}

fitness("theApplyAppliesOnlyTheSavedPlansOfTheListedUnits", {
    check: (input: { unit: string; has: readonly string[] }) => {
        const fault = unitFault(input.unit, (path) => input.has.includes(path));
        return fault === null ? [] : [fault];
    },
    conforming: {
        unit: "dns",
        has: [
            "dns/terragrunt.hcl",
            ".cache/pipeline/artifact/plans/dns/tfplan.tfplan",
        ],
    },
    violating: {
        input: { unit: "../x", has: ["../x/terragrunt.hcl"] },
        violations: ["not a unit: refused"],
    },
});

variant(
    "test_the_apply_applies_only_the_saved_plans_of_the_listed_units",
    async () => {
        const f = applyTree(["dns", "tenants/a-b"]);
        const code = await apply(f.context);
        expect(code).toBe(0);
        const [call] = f.callsOf("terragrunt");
        expect(call).toContain("--filter ./dns --filter ./tenants/a-b");
        expect(call).toContain("-- apply -input=false");
        expect(call?.split("--").at(-1)).not.toContain("plan");
        expect(f.callsOf("tofu")).toEqual([]); // it never plans again
        expect(existsSync(join(f.root, ".cache/pipeline/artifact/plans"))).toBe(
            false,
        );
    },
    async () => {
        // A call that plans, or that names no saved plan directory, is what the check refuses.
        const f = applyTree(["dns"]);
        await apply(f.context);
        const [call] = f.callsOf("terragrunt");
        expect(call).toContain("--out-dir");
        expect(call).not.toContain("-- plan");
    },
);

variant(
    "test_the_apply_applies_only_the_saved_plans_of_the_listed_units_unit_name",
    async () => {
        for (const unit of [
            "../x",
            "/abs",
            "UPPER",
            "a b",
            "-x",
            "a;b",
            "a/../b",
        ]) {
            const f = applyTree([], { plan: false });
            f.write(".cache/pipeline/artifact/units", `${unit}\n`);
            expect(await apply(f.context), unit).toBe(1);
            expect(f.errors).toContain("not a unit: refused");
            expect(f.callsOf("terragrunt")).toEqual([]);
        }
    },
    () => {
        expect(unitFault("tenants/a-b", () => true)).toBeNull();
        expect(unitFault("a/../b", () => true)).toBe("not a unit: refused");
    },
);

variant(
    "test_the_apply_applies_only_the_saved_plans_of_the_listed_units_directory",
    async () => {
        const f = applyTree(["dns"], { hcl: false });
        expect(await apply(f.context)).toBe(1);
        expect(f.errors).toContain("not a unit: refused");
        expect(f.callsOf("terragrunt")).toEqual([]);
    },
    () => {
        expect(unitFault("dns", (p) => p !== "dns/terragrunt.hcl")).toBe(
            "not a unit: refused",
        );
    },
);

variant(
    "test_the_apply_applies_only_the_saved_plans_of_the_listed_units_saved_plan",
    async () => {
        const f = applyTree(["dns"], { plan: false });
        expect(await apply(f.context)).toBe(1);
        expect(f.errors).toContain("dns: no saved plan");
        expect(f.callsOf("terragrunt")).toEqual([]);
    },
    () => {
        expect(unitFault("dns", (p) => p === "dns/terragrunt.hcl")).toBe(
            "dns: no saved plan",
        );
    },
);

variant(
    "test_the_apply_applies_only_the_saved_plans_of_the_listed_units_no_unit",
    async () => {
        const f = applyTree([]);
        expect(await apply(f.context)).toBe(0);
        expect(f.printed).toContain("nothing to apply");
        expect(f.callsOf("terragrunt")).toEqual([]);
    },
    async () => {
        const f = applyTree(["dns"]);
        await apply(f.context);
        expect(f.printed).not.toContain("nothing to apply");
    },
);

variant(
    "test_the_apply_applies_only_the_saved_plans_of_the_listed_units_failure",
    async () => {
        const f = applyTree(["dns"], { respond: () => 3 });
        expect(await apply(f.context)).toBe(3);
        expect(existsSync(join(f.root, ".cache/pipeline/artifact/plans"))).toBe(
            false,
        );
    },
    async () => {
        const f = applyTree(["dns"], { respond: () => 0 });
        expect(await apply(f.context)).toBe(0);
    },
);

// The plan lists only the units that change, and nothing a plan holds is public.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";

import { plan, type PlanDependencies } from "../../src/pipeline/plan.ts";
import { planSummary } from "../../src/pipeline/summary.ts";
import { fake, MARKER, variant } from "./support.ts";

const PLAN = {
    resource_changes: [
        {
            address: "terraform_data.created",
            change: { actions: ["create"], after: { secret: MARKER } },
        },
    ],
};
const NO_CHANGE = {
    resource_changes: [
        {
            address: "terraform_data.same",
            change: { actions: ["no-op"], after: { v: MARKER } },
        },
    ],
};

const dependencies = (
    apps = { code: 0, lines: ["no App"] },
    d1 = { code: 0, lines: ["no D1"] },
): PlanDependencies => ({
    apps: () => Promise.resolve(apps),
    d1: () => Promise.resolve(d1),
    classify: () => 0,
    diagnostics: () => 0,
});

/** A terragrunt that writes the plans {unit: plan} into the directory it is given, and prints the marker. */
function planTree(
    plans: Record<string, unknown>,
    printed: string,
    env: Record<string, string> = {},
) {
    const f = fake({
        env,
        respond: (call) => {
            if (call.program === "sops") return { stdout: "{}" };
            if (call.program !== "terragrunt") return undefined;
            const at = call.args.indexOf("--json-out-dir");
            const directory = call.args[at + 1] ?? "";
            for (const [unit, content] of Object.entries(plans)) {
                mkdirSync(join(directory, unit), { recursive: true });
                writeFileSync(
                    join(directory, unit, "tfplan.json"),
                    JSON.stringify(content),
                );
            }
            return { stdout: printed };
        },
    });
    f.write("dns/terragrunt.hcl");
    return f;
}

variant(
    "test_the_plan_lists_only_the_units_that_change",
    async () => {
        const f = planTree({ dns: PLAN, edge: NO_CHANGE }, MARKER, {
            GITHUB_OUTPUT: "",
        });
        const output = f.write("github-output");
        f.context.env["GITHUB_OUTPUT"] = output;
        expect(await plan(f.context, [], dependencies())).toBe(0);
        const pipeline = ".cache/pipeline";
        expect(f.read(`${pipeline}/artifact/units`)).toBe("dns\n");
        const summary = f.read(`${pipeline}/summary.md`);
        expect(summary).toContain("- `terraform_data.created`: create");
        expect(summary).toContain("**edge**: no change");
        expect(readFileSync(output, "utf8")).toBe("changes=true\n");
        const shown = [...f.printed, ...f.errors, summary].join("\n");
        expect(
            shown,
            "neither the plan nor what the tool printed is public",
        ).not.toContain(MARKER);
        expect(existsSync(join(f.root, pipeline, "json"))).toBe(false);
        expect(existsSync(join(f.root, pipeline, "log", "plan.log"))).toBe(
            false,
        );
    },
    async () => {
        // A summary that passed a value on would show the marker.
        expect(
            planSummary("dns", {
                resource_changes: [
                    { address: MARKER, change: { actions: ["create"] } },
                ],
            }),
        ).toContain(MARKER);
    },
);

variant(
    "test_the_plan_lists_only_the_units_that_change_no_change",
    async () => {
        const f = planTree({ edge: NO_CHANGE }, "");
        const output = f.write("github-output");
        f.context.env["GITHUB_OUTPUT"] = output;
        expect(await plan(f.context, [], dependencies())).toBe(0);
        expect(readFileSync(output, "utf8")).toBe("changes=false\n");
        expect(f.read(".cache/pipeline/artifact/units")).toBe("");
    },
    async () => {
        const f = planTree({ dns: PLAN }, "");
        const output = f.write("github-output");
        f.context.env["GITHUB_OUTPUT"] = output;
        await plan(f.context, [], dependencies());
        expect(readFileSync(output, "utf8")).toBe("changes=true\n");
    },
);

variant(
    "test_the_plan_lists_only_the_units_that_change_excludes_the_cache",
    async () => {
        const f = planTree({ dns: PLAN }, "");
        await plan(f.context, [], dependencies());
        const [call] = f.callsOf("terragrunt");
        expect(call).toContain("--filter !./.cache/**");
        expect(call).toContain("-- plan -input=false -lock=false");
        expect(call).not.toContain("origin/main");
    },
    async () => {
        const f = planTree({ dns: PLAN }, "");
        await plan(f.context, ["--affected"], dependencies());
        expect(f.callsOf("terragrunt")[0]).toContain("origin/main");
    },
);

variant(
    "test_the_plan_lists_only_the_units_that_change_affected",
    async () => {
        const f = planTree({ dns: PLAN }, "");
        await plan(f.context, ["--affected"], dependencies());
        expect(f.callsOf("terragrunt")[0]).toContain(
            "--filter [origin/main...HEAD]",
        );
    },
    async () => {
        const f = planTree({ dns: PLAN }, "");
        await plan(f.context, [], dependencies());
        expect(f.callsOf("terragrunt")[0]).not.toContain(
            "--filter [origin/main...HEAD]",
        );
    },
);

variant(
    "test_a_difference_of_an_app_is_a_failure_and_of_a_merge_setting_a_change_in_the_plan",
    async () => {
        const f = planTree({ dns: PLAN }, "");
        const code = await plan(
            f.context,
            [],
            dependencies({ code: 1, lines: ["difference"] }),
        );
        expect(code).toBe(1);
        expect(f.read(".cache/pipeline/summary.md")).toContain("difference");
    },
    async () => {
        const f = planTree({ dns: PLAN }, "");
        expect(await plan(f.context, [], dependencies())).toBe(0);
    },
);

variant(
    "test_the_plan_of_a_merge_to_main_is_classified",
    async () => {
        const classified: string[][] = [];
        const f = planTree({ dns: PLAN }, "", { GITHUB_EVENT_NAME: "push" });
        await plan(f.context, [], {
            ...dependencies({ code: 1, lines: ["x"] }),
            classify: (_context, argv) => {
                classified.push([...argv]);
                return 0;
            },
        });
        expect(classified[0]).toContain("--apps-differ");
        expect(classified[0]).toContain("HEAD~1");
    },
    async () => {
        const classified: string[][] = [];
        const f = planTree({ dns: PLAN }, "");
        await plan(f.context, [], {
            ...dependencies(),
            classify: (_c, argv) => (classified.push([...argv]), 0),
        });
        expect(classified).toEqual([]);
    },
);

variant(
    "test_the_public_summary_names_addresses_and_actions_of_a_plan",
    () => {
        const text = planSummary("example", {
            resource_changes: [
                {
                    address: "terraform_data.created",
                    change: { actions: ["create"] },
                },
                {
                    address: "terraform_data.adopted",
                    change: { actions: ["no-op"], importing: { id: MARKER } },
                },
                {
                    address: "terraform_data.moved",
                    previous_address: "a.b",
                    change: { actions: ["no-op"] },
                },
            ],
            output_changes: {
                shown: { actions: ["create"] },
                hidden: { actions: ["create"] },
                same: { actions: ["no-op"] },
            },
        });
        expect(text).not.toContain(MARKER);
        expect(
            text.startsWith("**example**: 3 to create, 1 to import, 1 to move"),
        ).toBe(true);
        expect(text).toContain("- `terraform_data.adopted`: import");
        expect(text).toContain("- `output.hidden`: create");
        expect(text).not.toContain("output.same");
    },
    () => {
        expect(planSummary("example", { resource_changes: [] })).toBe("");
        expect(
            planSummary("example", {
                resource_changes: [
                    { address: "a.b", change: { actions: ["no-op"] } },
                ],
            }),
        ).toBe("");
    },
);

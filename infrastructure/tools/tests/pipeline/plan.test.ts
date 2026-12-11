// The plan lists only the units that change, and nothing a plan holds is public.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { basename, join } from "node:path";

import { expect } from "vitest";

import {
    annotation,
    plain,
    plan,
    type PlanDependencies,
} from "../../src/pipeline/plan.ts";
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

const annotations = (f: { printed: string[] }): string[] =>
    f.printed.filter((line) => line.startsWith("::error "));

/** A plan whose terragrunt fails and writes the report of the units given as {name: result}. */
function failingTree(
    results: Record<string, string>,
    sopsFails = false,
): ReturnType<typeof fake> {
    const f = fake({
        respond: (call) => {
            if (call.program === "sops")
                return sopsFails ? { status: 1 } : { stdout: "{}" };
            if (call.program !== "terragrunt") return undefined;
            const report = call.args[call.args.indexOf("--report-file") + 1];
            writeFileSync(
                report ?? "",
                JSON.stringify(
                    Object.entries(results).map(([Name, Result]) => ({
                        Name,
                        Result,
                    })),
                ),
            );
            return { status: 1 };
        },
    });
    f.write("dns/terragrunt.hcl");
    return f;
}

variant(
    "test_a_failed_plan_names_the_unit_and_the_reason_in_the_log",
    async () => {
        const f = failingTree({ "edge/zone": "failed", dns: "succeeded" });
        expect(await plan(f.context, [], dependencies())).toBe(1);
        const [found, ...others] = annotations(f);
        expect(others).toEqual([]);
        expect(found).toContain("edge/zone");
        expect(found).toContain("the plan failed");
        expect(found, "only the unit that failed").not.toContain("dns");
    },
    async () => {
        const f = planTree({ dns: PLAN }, "");
        expect(await plan(f.context, [], dependencies())).toBe(0);
        expect(annotations(f), "a plan that passes prints no error").toEqual(
            [],
        );
    },
);

variant(
    "test_a_failed_plan_names_the_unit_and_the_reason_in_the_log_difference_of_an_app",
    async () => {
        const f = planTree({ dns: PLAN }, "");
        const code = await plan(
            f.context,
            [],
            dependencies({
                code: 1,
                lines: ["apps/demo.json: no installation"],
            }),
        );
        expect(code).toBe(1);
        const [found, ...others] = annotations(f);
        expect(others).toEqual([]);
        expect(found).toContain("Apps differ from their files");
        expect(found).toContain("apps/demo.json: no installation");
    },
    async () => {
        const f = planTree({ dns: PLAN }, "");
        await plan(f.context, [], dependencies());
        expect(annotations(f).join()).not.toContain("Apps differ");
    },
);

variant(
    "test_a_failed_plan_names_the_unit_and_the_reason_in_the_log_stage",
    async () => {
        const f = failingTree({}, true);
        expect(await plan(f.context, [], dependencies())).not.toBe(0);
        const [found, ...others] = annotations(f);
        expect(others).toEqual([]);
        expect(found).toContain("credentials");
    },
    async () => {
        const f = failingTree({});
        await plan(f.context, [], dependencies());
        const [found] = annotations(f);
        expect(found, "a run that stopped before any unit ran").toContain(
            "before any unit ran",
        );
    },
);

variant(
    "test_a_failed_plan_names_the_unit_and_the_reason_in_the_log_no_command_injection",
    async () => {
        const f = planTree({ dns: PLAN }, "");
        await plan(
            f.context,
            [],
            dependencies({ code: 1, lines: ["x::error::stop-commands"] }),
        );
        expect(annotations(f)).toHaveLength(1);
        expect(f.printed.join("\n")).not.toContain("x::error::");
        expect(plain("a%b\nc::d\r")).toBe("ab;c: :d");
    },
    async () => {
        expect(annotation("t", "line one\nline two")).not.toContain("\n");
    },
);

/** A tree of two units, dns and ledger, whose state bucket holds the state of dns alone. */
/** A tree of the units dns, ledger and bootstrap (excluded); terragrunt answers with the report given as {name: result}. */
function stateTree(
    listing: { status: number; stdout: string },
    env = {},
    report: Record<string, string> = {},
    rootHcl = 'locals {\n  state_bucket = "the-state"\n}\n',
) {
    const f = fake({
        env,
        respond: (call) => {
            if (call.program === "sops") return { stdout: "{}" };
            if (call.program === "gcloud" && call.args[0] === "storage")
                return listing;
            if (call.program !== "terragrunt") return undefined;
            const entries = Object.entries(report);
            if (entries.length === 0) return undefined;
            const file = call.args[call.args.indexOf("--report-file") + 1];
            writeFileSync(
                file ?? "",
                JSON.stringify(
                    entries.map(([Name, Result]) => ({
                        // Terragrunt names a unit from the folder above the tree: ROOT stands for it.
                        Name: Name.replace(
                            "ROOT",
                            basename(call.options.cwd ?? ""),
                        ),
                        Result,
                    })),
                ),
            );
            return {
                status: entries.some(([, r]) => r === "failed") ? 1 : 0,
            };
        },
    });
    f.write("root.hcl", rootHcl);
    f.write("dns/terragrunt.hcl");
    f.write("ledger/terragrunt.hcl");
    f.write("bootstrap/terragrunt.hcl", "exclude {\n  if = true\n}\n");
    return f;
}
const DNS_ONLY = { status: 0, stdout: "gs://the-state/dns/default.tfstate\n" };

variant(
    "test_the_plan_lists_only_the_units_that_change_skips_a_unit_without_state",
    async () => {
        const f = stateTree(DNS_ONLY, { GITHUB_ACTIONS: "true" });
        expect(await plan(f.context, ["--affected"], dependencies())).toBe(0);
        const [call] = f.callsOf("terragrunt");
        expect(call).toContain("--filter !./ledger");
        expect(call).not.toContain("!./dns");
        expect(call).not.toContain("!./bootstrap");
        expect(f.read(".cache/pipeline/summary.md")).toContain(
            "**ledger**: not planned",
        );
        expect(f.printed.join("\n")).toContain("mise run pipeline:plan");
    },
    async () => {
        // On the maintainer's machine the plan is the one that creates the state: nothing is skipped.
        const local = stateTree(DNS_ONLY);
        await plan(local.context, ["--affected"], dependencies());
        expect(local.callsOf("terragrunt")[0]).not.toContain("!./ledger");
        // A listing that failed proves nothing: every unit is planned.
        const failed = stateTree(
            { status: 1, stdout: "" },
            { GITHUB_ACTIONS: "true" },
        );
        await plan(failed.context, ["--affected"], dependencies());
        expect(failed.callsOf("terragrunt")[0]).not.toContain("!./ledger");
    },
);

variant(
    "test_the_plan_lists_only_the_units_that_change_a_skipped_unit_terragrunt_still_ran",
    async () => {
        // The negated filter did not hold against the units the Git filter found (run 48805936725): the
        // unit without state ran and failed on loading it, which is not a failure of the plan.
        const f = stateTree(
            DNS_ONLY,
            { GITHUB_ACTIONS: "true" },
            {
                "ROOT/ledger": "failed",
                "ROOT/dns": "succeeded",
            },
        );
        expect(await plan(f.context, ["--affected"], dependencies())).toBe(0);
        expect(annotations(f)).toEqual([]);
        const summary = f.read(".cache/pipeline/summary.md");
        expect(summary).toContain("**ledger**: not planned");
        expect(summary).not.toContain("the plan failed");
    },
    async () => {
        // A unit with state that fails still fails the plan.
        const f = stateTree(
            DNS_ONLY,
            { GITHUB_ACTIONS: "true" },
            {
                "ROOT/dns": "failed",
                "ROOT/ledger": "failed",
            },
        );
        expect(await plan(f.context, ["--affected"], dependencies())).toBe(1);
        const [found, ...others] = annotations(f);
        expect(others).toEqual([]);
        expect(found).toContain("/dns");
    },
);

variant(
    "test_the_plan_lists_only_the_units_that_change_a_tree_without_a_state_bucket",
    async () => {
        // A tree whose states are not in a bucket (a local backend) has no listing to read: nothing is skipped.
        const f = stateTree(
            DNS_ONLY,
            { GITHUB_ACTIONS: "true" },
            {},
            "terraform {}\n",
        );
        expect(await plan(f.context, ["--affected"], dependencies())).toBe(0);
        expect(f.callsOf("gcloud").join("\n")).not.toContain("storage");
        expect(f.callsOf("terragrunt")[0]).not.toContain("!./ledger");
    },
    async () => {
        const f = stateTree(DNS_ONLY, { GITHUB_ACTIONS: "true" });
        await plan(f.context, ["--affected"], dependencies());
        expect(f.callsOf("terragrunt")[0]).toContain("!./ledger");
    },
);

// The plan lists only the units that change, and nothing a plan holds is public.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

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
): PlanDependencies => ({
    apps: () => Promise.resolve(apps),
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

/** A tree whose unit `access` reads a secret of Secret Manager; gcloud lists its versions as given, terragrunt fails the units given as {name: result}. */
function secretTree(
    versions: { status: number; stdout: string },
    report: Record<string, string> = {},
) {
    const f = fake({
        respond: (call) => {
            if (call.program === "sops") return { stdout: "{}" };
            if (call.program === "gcloud" && call.args[0] === "secrets")
                return versions;
            if (call.program !== "terragrunt") return undefined;
            const entries = Object.entries(report);
            if (entries.length === 0) return undefined;
            const file = call.args[call.args.indexOf("--report-file") + 1];
            writeFileSync(
                file ?? "",
                JSON.stringify(
                    entries.map(([Name, Result]) => ({ Name, Result })),
                ),
            );
            return { status: 1 };
        },
    });
    f.write("root.hcl", 'locals {\n  project      = "the-project"\n}\n');
    f.write("dns/terragrunt.hcl");
    f.write("access/terragrunt.hcl");
    f.write(
        "access/access.tf",
        'data "google_secret_manager_secret_version" "client" {\n  secret = "the-client"\n}\n',
    );
    return f;
}

const terragruntLine = (f: ReturnType<typeof fake>): string =>
    f.callsOf("terragrunt").join("\n");

variant(
    "test_a_unit_waiting_for_a_secret_is_left_out_of_the_plan",
    async () => {
        const f = secretTree(
            { status: 1, stdout: "" },
            { access: "failed", dns: "succeeded" },
        );
        expect(await plan(f.context, [], dependencies())).toBe(0);
        expect(terragruntLine(f)).toContain("--filter !./access");
        expect(f.callsOf("gcloud").join("\n")).toContain(
            "secrets versions list the-client --project=the-project --filter=state:enabled",
        );
        expect(annotations(f)).toEqual([]);
        const warning = f.printed.find((line) => line.startsWith("::warning "));
        expect(warning).toContain("access");
        expect(warning).toContain("the-client");
        expect(f.read(".cache/pipeline/summary.md")).toContain(
            "**access**: not planned",
        );
        // A secret with no enabled version waits too.
        const empty = secretTree({ status: 0, stdout: "" });
        await plan(empty.context, [], dependencies());
        expect(terragruntLine(empty)).toContain("--filter !./access");
    },
    async () => {
        // A secret with an enabled version is planned, and the failure of its unit fails the plan.
        const f = secretTree(
            { status: 0, stdout: "projects/1/secrets/the-client/versions/1\n" },
            { access: "failed" },
        );
        expect(await plan(f.context, [], dependencies())).toBe(1);
        expect(terragruntLine(f)).not.toContain("!./access");
        expect(f.printed.join("\n")).not.toContain("::warning ");
        expect(annotations(f).join()).toContain("access");
    },
);

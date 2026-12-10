// The approval of an apply by the pipeline (ADR-0021): the classification of the plans, the list of
// doors, the verdict of the reviewer and the choice of the Environment.
//
// They run the decisions on plans written here as data; what only a run on GitHub shows (the
// Environment, the reviewer's status) is not verified here.
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";

import {
    classify,
    classifyMain,
    type CombinedStatus,
    decide,
    type Pull,
    readPlans,
    readUnits,
    render,
    verdictFaults,
} from "../../src/pipeline/classify.ts";
import { DOORS, doorsToml, fake, tree, variant } from "./support.ts";

type Change = [
    address: string,
    kind: string,
    actions: string[],
    extra: Record<string, unknown>,
];

function plan(...changes: Change[]): Record<string, unknown> {
    return {
        format_version: "1.2",
        resource_changes: changes.map(([address, type, actions, extra]) => ({
            address,
            type,
            change: { actions, ...extra },
        })),
    };
}

const RECORD = ["cloudflare_dns_record.www", "cloudflare_dns_record"] as const;

function one(
    actions: string[],
    extra: Record<string, unknown> = {},
    address: string = RECORD[0],
    kind: string = RECORD[1],
): Record<string, unknown> {
    return plan([address, kind, actions, extra]);
}

function reasons(
    plans: Record<string, unknown>,
    options: {
        units?: string[];
        changed?: string[] | null;
        appsDiffer?: boolean;
    } = {},
): string[] {
    const { clear, findings } = classify(
        plans,
        options.units ?? Object.keys(plans),
        DOORS,
        options.changed === undefined ? [] : options.changed,
        options.appsDiffer ?? false,
    );
    expect(clear).toBe(findings.length === 0);
    return [...new Set(findings.map(([, , reason]) => reason))].toSorted();
}

variant(
    "test_a_create_or_an_update_of_a_reversible_type_is_clear",
    () => {
        expect(reasons({ dns: one(["create"]) })).toEqual([]);
        expect(reasons({ dns: one(["update"]) })).toEqual([]);
        expect(reasons({ dns: one(["no-op"]) })).toEqual([]);
        expect(reasons({ dns: { format_version: "1.2" } })).toEqual([]);
    },
    () => {
        expect(reasons({ dns: one(["delete"]) })).toEqual(["destroy"]);
        expect(reasons({ dns: one(["delete", "create"]) })).toEqual([
            "replace",
        ]);
        expect(reasons({ dns: one(["create", "delete"]) })).toEqual([
            "replace",
        ]);
        expect(
            reasons({ dns: one(["no-op"], { importing: { id: "x" } }) }),
        ).toEqual(["import"]);
        expect(
            reasons({ dns: one(["create"], { importing: { id: "x" } }) }),
        ).toEqual(["import"]);
    },
);

variant(
    "test_a_door_is_not_clear_whatever_its_action",
    () => {
        const secret = one(
            ["update"],
            {},
            "github_actions_secret.x",
            "github_actions_secret",
        );
        expect(reasons({ u: secret })).toEqual([
            "door (github_actions_secret)",
        ]);
        const ruleset = plan([
            "a.b",
            "github_repository_ruleset",
            ["create"],
            {},
        ]);
        expect(reasons({ u: ruleset })).toEqual([
            "door (github_repository_ruleset)",
        ]);
    },
    () => {
        // The same action on a reversible type is clear: the list is what decides.
        expect(reasons({ u: one(["update"]) })).toEqual([]);
        expect(
            reasons({
                u: plan(["a.b", "github_repository_ruleset", ["no-op"], {}]),
            }),
        ).toEqual([]);
    },
);

variant(
    "test_what_is_not_recognised_is_a_door",
    () => {
        expect(
            reasons({ u: one(["create"], {}, RECORD[0], "some_new_resource") }),
        ).toEqual(["unknown type (some_new_resource)"]);
        expect(reasons({ u: one(["forget"]) })).toEqual(["forget"]);
        const moved = one(["create"]);
        Object.assign(
            (moved["resource_changes"] as Record<string, unknown>[])[0] ?? {},
            { previous_address: "a.b" },
        );
        expect(reasons({ u: moved })).toEqual(["move"]);
    },
    () => {
        expect(
            reasons({
                u: one(["create"], {}, RECORD[0], "cloudflare_dns_record"),
            }),
        ).toEqual([]);
        expect(reasons({ u: one(["read"]) })).toEqual([]);
    },
);

variant(
    "test_what_cannot_be_read_is_a_door",
    () => {
        expect(reasons({ u: null })).toEqual(["unreadable"]);
        expect(reasons({ u: { resource_changes: [] } })).toEqual([
            "unreadable",
        ]);
        expect(
            reasons({ u: { format_version: "1.2", errored: true } }),
        ).toEqual(["unreadable"]);
        expect(
            reasons({ u: { format_version: "1.2", resource_changes: "x" } }),
        ).toEqual(["unreadable"]);
        expect(reasons({ u: plan(["a.b", "t", [], {}]) })).toEqual([
            "unreadable",
        ]);
        // A unit listed as changed whose plan is missing.
        expect(reasons({}, { units: ["ghost"] })).toEqual(["unreadable"]);
        // A changed resource that names no address.
        const broken = {
            format_version: "1.2",
            resource_changes: [{ change: { actions: ["create"] } }],
        };
        expect(reasons({ u: broken })).toEqual(["unreadable"]);
    },
    () => {
        expect(
            reasons({ u: { format_version: "1.2", resource_changes: [] } }),
        ).toEqual([]);
        expect(reasons({ u: one(["update"]) }, { units: ["u"] })).toEqual([]);
    },
);

const withDoorAddresses = (patterns: string[]): typeof DOORS => ({
    ...DOORS,
    door_addresses: patterns,
});

variant(
    "test_a_door_unit_and_a_door_address_are_doors_of_their_own",
    () => {
        const apex = classify(
            { dns: one(["update"], {}, "cloudflare_dns_record.apex") },
            ["dns"],
            withDoorAddresses(["cloudflare_dns_record.apex*"]),
            [],
        );
        expect(apex.clear).toBe(false);
        expect(apex.findings[0]?.[2]).toBe("door (address)");
        const unit = classify(
            { bootstrap: one(["create"]) },
            ["bootstrap"],
            DOORS,
            [],
        );
        expect(unit.clear).toBe(false);
        expect(unit.findings[0]?.[2]).toBe("door (unit)");
    },
    () => {
        const www = classify(
            { dns: one(["update"], {}, "cloudflare_dns_record.www") },
            ["dns"],
            withDoorAddresses(["cloudflare_dns_record.apex*"]),
            [],
        );
        expect(www.clear).toBe(true);
        expect(
            classify({ edge: one(["create"]) }, ["edge"], DOORS, []).clear,
        ).toBe(true);
    },
);

variant(
    "test_the_files_the_apply_runs_from_make_a_door_of_the_commit",
    () => {
        for (const path of [
            ".github/workflows/apply.yml",
            "doors.toml",
            "tools/src/pipeline/classify.ts",
            "secrets/handovers",
            "apps/cocreiamo-ai-author.json",
            "bootstrap/identity.tf",
        ]) {
            expect(
                reasons({ dns: one(["update"]) }, { changed: [path] }),
            ).toEqual(["control file"]);
        }
        // What the commit touches could not be read.
        expect(
            classify({ dns: one(["update"]) }, ["dns"], DOORS, null).clear,
        ).toBe(false);
    },
    () => {
        expect(
            reasons(
                { dns: one(["update"]) },
                { changed: ["dns/zones.tf", "work/x.md"] },
            ),
        ).toEqual([]);
    },
);

variant(
    "test_a_commit_of_the_monorepo_names_its_files_from_the_root",
    () => {
        // Git names the files of a commit from the root of the repository: this folder's control
        // files carry its name, the workflows and the tool runner's are at the root.
        for (const path of [
            "infrastructure/doors.toml",
            "infrastructure/tools/src/pipeline/classify.ts",
            "infrastructure/secrets/handovers",
            "infrastructure/bootstrap/identity.tf",
            ".github/workflows/apply.yml",
            ".github/actions/install-tools/action.yml",
            "mise.toml",
            "mise.lock",
        ]) {
            expect(
                reasons({ dns: one(["update"]) }, { changed: [path] }),
                path,
            ).toEqual(["control file"]);
        }
    },
    () => {
        // What is not a control file of this folder, or of the root, is no door.
        for (const path of [
            "infrastructure/dns/zones.tf",
            "infrastructure/work/x.md",
            "services/status/mise.toml",
            "www/bootstrap/page.html",
            "architecture/doors.toml",
        ]) {
            expect(
                reasons({ dns: one(["update"]) }, { changed: [path] }),
                path,
            ).toEqual([]);
        }
    },
);

variant(
    "test_the_apps_that_differ_are_a_door",
    () => {
        expect(reasons({ u: one(["update"]) }, { appsDiffer: true })).toEqual([
            "the Apps differ from their files",
        ]);
    },
    () => {
        expect(reasons({ u: one(["update"]) }, { appsDiffer: false })).toEqual(
            [],
        );
    },
);

variant(
    "test_the_plans_are_read_from_the_files_of_a_run",
    () => {
        const root = tree();
        mkdirSync(join(root, "@HEAD", "dns"), { recursive: true });
        writeFileSync(
            join(root, "@HEAD", "dns", "tfplan.json"),
            '{"format_version": "1.2"}',
        );
        mkdirSync(join(root, "edge"));
        writeFileSync(join(root, "edge", "tfplan.json"), "not json");
        expect(readPlans(root)).toEqual({
            dns: { format_version: "1.2" },
            edge: null,
        });
    },
    () => {
        expect(readPlans(tree())).toEqual({});
        expect(readUnits(join(tree(), "missing"))).toBeNull();
    },
);

variant(
    "test_the_output_names_addresses_and_reasons_and_nothing_else",
    () => {
        const secretValue = "marker-5b1e-never-public";
        const leaking = one(
            ["update"],
            { after: { value: secretValue } },
            "github_actions_secret.x",
            "github_actions_secret",
        );
        const { clear, findings } = classify({ u: leaking }, ["u"], DOORS, []);
        expect(render(clear, findings)).not.toContain(secretValue);
        expect(render(true, [])).toContain("may approve this apply itself");
    },
    () => {
        const { clear, findings } = classify(
            { u: one(["delete"]) },
            ["u"],
            DOORS,
            [],
        );
        expect(render(clear, findings)).toContain("cloudflare_dns_record.www");
        expect(render(clear, findings)).not.toContain(
            "may approve this apply itself",
        );
    },
);

// ---- The verdict ------------------------------------------------------------------------

const SHA = "a".repeat(40);
const HEAD = "b".repeat(40);
const AUTHORS = ["cocreiamo-ai-author[bot]"];

const pull = (over: Partial<Pull> = {}): Pull => ({
    merged: true,
    merge_commit_sha: SHA,
    base: { ref: "main" },
    head: { sha: HEAD },
    user: { login: "cocreiamo-ai-author[bot]" },
    ...over,
});

function status(
    over: {
        state?: string;
        writer?: string;
        head?: string;
        context?: string;
    } = {},
): CombinedStatus {
    return {
        sha: over.head ?? HEAD,
        statuses: [
            {
                context: over.context ?? "judge/verdict",
                state: over.state ?? "success",
                creator: { login: over.writer ?? "cocreiamo-ai-reviewer[bot]" },
            },
        ],
    };
}

function faults(
    over: {
        pull?: Pull | null;
        authors?: string[];
        status?: CombinedStatus | null;
    } = {},
): string[] {
    return verdictFaults(
        SHA,
        over.pull === undefined ? pull() : over.pull,
        over.authors ?? AUTHORS,
        over.status === undefined ? status() : over.status,
        DOORS,
    );
}

variant(
    "test_a_positive_verdict_of_the_reviewer_on_the_head_holds",
    () => {
        expect(faults()).toEqual([]);
    },
    () => {
        const wrong = [
            faults({ pull: null }),
            faults({ pull: pull({ merged: false }) }),
            faults({ pull: pull({ merge_commit_sha: "c".repeat(40) }) }),
            faults({ pull: pull({ base: { ref: "other" } }) }),
            faults({ status: { sha: HEAD, statuses: [] } }),
            faults({ status: status({ state: "failure" }) }),
            faults({ status: status({ state: "pending" }) }),
            faults({ status: status({ writer: "somebody" }) }),
            faults({ status: status({ context: "other" }) }),
            faults({ status: status({ head: "c".repeat(40) }) }),
            // The reviewer is among the authors of the change.
            faults({ authors: ["cocreiamo-ai-reviewer[bot]"] }),
            faults({
                pull: pull({ user: { login: "cocreiamo-ai-reviewer[bot]" } }),
            }),
        ];
        for (const found of wrong) expect(found.length).toBeGreaterThan(0);
    },
);

variant(
    "test_the_pipeline_approves_only_when_everything_holds",
    () => {
        expect(decide(true, true, []).auto).toBe(true);
    },
    () => {
        expect(decide(false, true, []).auto).toBe(false);
        expect(decide(true, false, []).auto).toBe(false);
        expect(decide(true, true, ["no verdict"]).auto).toBe(false);
        expect(decide(false, false, ["no verdict"]).auto).toBe(false);
    },
);

/** The `auto` outputs of the gate, for each (doors text, reader) of `steps`. */
function gateOutputs(
    steps: {
        doors: string | null;
        reader: () => {
            pull: Pull | null;
            authors: string[];
            status: CombinedStatus | null;
        };
    }[],
): string[] {
    const root = tree();
    const output = join(root, "output");
    const lines: string[] = [];
    steps.forEach(({ doors, reader }, number) => {
        const path = join(root, `doors${String(number)}.toml`);
        if (doors !== null) writeFileSync(path, doors);
        const { context } = fake({
            root,
            env: { GITHUB_OUTPUT: output, PLAN_CLEAR: "true" },
        });
        classifyMain(
            context,
            ["gate", "--repository", "o/r", "--sha", SHA, "--doors", path],
            reader,
        );
    });
    lines.push(
        ...readFileSync(output, "utf8")
            .split(/\s+/)
            .filter((l) => l !== ""),
    );
    return lines;
}

const good = () => ({ pull: pull(), authors: AUTHORS, status: status() });

variant(
    "test_the_gate_approves_when_the_switch_is_on_and_the_verdict_holds",
    () => {
        expect(gateOutputs([{ doors: doorsToml(true), reader: good }])).toEqual(
            ["auto=true"],
        );
    },
    () => {
        const steps = [
            {
                doors: doorsToml(true),
                reader: () => {
                    throw new Error("down");
                },
            },
            { doors: doorsToml(false), reader: good },
            { doors: null, reader: good },
            {
                doors: doorsToml(true),
                reader: () => ({
                    pull: pull(),
                    authors: AUTHORS,
                    status: status({ state: "failure" }),
                }),
            },
        ];
        expect(gateOutputs(steps)).toEqual([
            "auto=false",
            "auto=false",
            "auto=false",
            "auto=false",
        ]);
    },
);

variant(
    "test_a_forgotten_object_goes_to_the_maintainer",
    () => {
        expect(reasons({ u: one(["forget"]) })).toEqual(["forget"]);
    },
    () => {
        expect(reasons({ u: one(["no-op"]) })).toEqual([]);
    },
);

const read = (file: string): string => {
    try {
        return readFileSync(file, "utf8");
    } catch {
        return "";
    }
};

/** The verdict the command writes for the workflow, from files laid out as a run does. */
function runCommand(
    unitsText: string | null,
    planText: string,
    extra: string[] = [],
): { output: string; summary: string } {
    const root = tree();
    mkdirSync(join(root, "plans", "dns"), { recursive: true });
    writeFileSync(join(root, "plans", "dns", "tfplan.json"), planText);
    writeFileSync(join(root, "doors.toml"), doorsToml(false));
    const units = join(root, "units");
    if (unitsText !== null) writeFileSync(units, unitsText);
    const output = join(root, "output");
    const summary = join(root, "summary");
    const { context } = fake({ root, env: { GITHUB_OUTPUT: output } });
    const code = classifyMain(context, [
        "classify",
        "--json-dir",
        join(root, "plans"),
        "--units",
        units,
        "--summary",
        summary,
        ...extra,
    ]);
    expect(code).toBe(0);
    return { output: read(output), summary: read(summary) };
}

variant(
    "test_the_command_writes_the_verdict_the_workflow_reads",
    () => {
        const { output, summary } = runCommand(
            "dns\n",
            JSON.stringify(one(["update"])),
            ["--changed-from", "HEAD"],
        );
        expect(output).toBe("clear=true\n");
        expect(summary).toContain("may approve this apply itself");
    },
    () => {
        // A door, a list of units that cannot be read, and doors that cannot be read each leave
        // the verdict closed: the person approves.
        expect(
            runCommand("dns\n", JSON.stringify(one(["delete"]))).output,
        ).toBe("clear=false\n");
        expect(
            runCommand(null, JSON.stringify(one(["update"])), [
                "--changed-from",
                "HEAD",
            ]).output,
        ).toBe("clear=false\n");
        // What the commit touches is not said: closed.
        expect(
            runCommand("dns\n", JSON.stringify(one(["update"]))).output,
        ).toBe("clear=false\n");
        expect(
            runCommand("dns\n", JSON.stringify(one(["update"])), [
                "--changed-from",
                "HEAD",
                "--doors",
                "/nonexistent/doors.toml",
            ]).output,
        ).toBe("clear=false\n");
    },
);

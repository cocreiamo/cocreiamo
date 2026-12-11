// Verifications of the pipeline that need only the repository: the workflows as they are written, the
// lists the pipeline reads, the list of doors. What only a run on GitHub can show (the federation,
// the approval) is not verified here.
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect } from "vitest";

import {
    parseTomlText,
    parseYamlText,
} from "../../../../shared/core/src/index.ts";
import { apply } from "../../src/pipeline/apply.ts";
import { loadDoors, typeClass } from "../../src/pipeline/classify.ts";
import { fake, variant } from "../pipeline/support.ts";

const infrastructure = resolve(import.meta.dirname, "../../..");
const repository = resolve(infrastructure, "..");
const source = (name: string): string =>
    readFileSync(join(infrastructure, "tools/src/pipeline", name), "utf8");

interface Step {
    run?: string;
    uses?: string;
    id?: string;
    with?: Record<string, unknown>;
    [key: string]: unknown;
}
interface Job {
    name?: string;
    needs?: unknown;
    environment?: unknown;
    if?: unknown;
    steps: Step[];
    outputs?: Record<string, string>;
    permissions?: Record<string, unknown>;
    [key: string]: unknown;
}
interface Workflow {
    on: Record<string, unknown>;
    concurrency?: unknown;
    jobs: Record<string, Job>;
}

const workflowDirectory = join(repository, ".github/workflows");
const workflowFiles = (): string[] =>
    readdirSync(workflowDirectory)
        .filter((n) => n.endsWith(".yml"))
        .toSorted();
const workflowTexts = (): Record<string, string> =>
    Object.fromEntries(
        workflowFiles().map((n) => [
            n,
            readFileSync(join(workflowDirectory, n), "utf8"),
        ]),
    );
const workflows = (): Record<string, Workflow> =>
    Object.fromEntries(
        Object.entries(workflowTexts()).map(([n, text]) => [
            n,
            parseYamlText(n, text) as Workflow,
        ]),
    );
const workflow = (name: string): Workflow => workflows()[name] as Workflow;
const commands = (job: Job): string[] =>
    job.steps.flatMap((s) => (s.run === undefined ? [] : [s.run]));
const actions = (job: Job): string[] =>
    job.steps.flatMap((s) =>
        s.uses === undefined ? [] : [s.uses.split("@")[0] ?? ""],
    );
const clone = <T>(value: T): T => structuredClone(value);
/** The jobs a job waits for: the generator writes a list, a hand-written workflow may write one name. */
const needsOf = (job: Job): string[] =>
    Array.isArray(job.needs)
        ? (job.needs as string[])
        : job.needs === undefined
          ? []
          : [String(job.needs)];
const without = (job: Job, fragment: string): void => {
    job.steps = job.steps.filter((s) => !(s.run ?? "").includes(fragment));
};

// ---- No value of a resource in public ---------------------------------------------------------

/** A workflow reaches OpenTofu only through the tasks, and publishes the summary and nothing else. */
export function publicationFaults(name: string, text: string): string[] {
    const faults: string[] = [];
    for (const line of text.split("\n")) {
        const command =
            /^\s*(- )?run:/.test(line) ||
            /^\s+(gh|mise|cat|printf) /.test(line);
        if (command && /\b(tofu|terragrunt)\b/.test(line))
            faults.push(`${name}: ${line.trim()}`);
    }
    for (const match of text.matchAll(/(?:--body-file|cat) (\S+)/g)) {
        if (match[1] !== ".cache/pipeline/summary.md")
            faults.push(`${name}: publishes ${match[1] ?? ""}`);
    }
    // The comment task publishes the summary unless it is given another file.
    for (const match of text.matchAll(/pipeline:comment-plan -- (\S+)/g)) {
        if (match[1] !== "infrastructure/.cache/pipeline/summary.md")
            faults.push(`${name}: publishes ${match[1] ?? ""}`);
    }
    if (text.includes("tg_comment"))
        faults.push(`${name}: the official action writes the comment`); // GAP-002
    return faults;
}

variant(
    "test_no_resource_value_in_public_workflows",
    () => {
        for (const [name, text] of Object.entries(workflowTexts()))
            expect(publicationFaults(name, text), name).toEqual([]);
    },
    () => {
        const text = workflowTexts()["plan.yml"] ?? "";
        expect(
            publicationFaults(
                "plan.yml",
                `${text}      - run: tofu show plan\n`,
            ).length,
        ).toBeGreaterThan(0);
        expect(
            publicationFaults(
                "plan.yml",
                text.replaceAll(
                    "mise run //:pipeline:comment-plan",
                    "mise run //:pipeline:comment-plan -- infrastructure/.cache/pipeline/log/plan.log",
                ),
            ).length,
        ).toBeGreaterThan(0);
        expect(
            publicationFaults("plan.yml", `${text}          tg_comment: true\n`)
                .length,
        ).toBeGreaterThan(0);
    },
);

// ---- Every change is planned ------------------------------------------------------------------

export function plannedFaults(
    plan: Workflow,
    texts: Record<string, string>,
): string[] {
    const faults: string[] = [];
    const job = plan.jobs["plan"] ?? { steps: [] };
    if (!("workflow_call" in plan.on))
        faults.push("the plan is not a workflow the CI calls");
    const ci = texts["ci.yml"] ?? "";
    if (!ci.includes("uses: ./.github/workflows/plan.yml"))
        faults.push("a pull request starts no plan");
    else if (
        !/ {2}required:[\s\S]*?needs:\n(?: {6}- .*\n)*? {6}- plan\n/.test(ci)
    )
        faults.push("a red plan does not stop a merge");
    if (job.environment !== "plan")
        faults.push("the plan is not made with the identity that only reads");
    if (!commands(job).includes("mise run pipeline:plan -- --affected"))
        faults.push("the changed units are not planned");
    if (!commands(job).includes("mise run //:pipeline:comment-plan"))
        faults.push("the summary is not written on the pull request");
    // Never the trigger that gives a fork the secrets of the repository.
    for (const [name, text] of Object.entries(texts))
        if (text.includes("pull_request_target"))
            faults.push(`${name}: gives a fork the secrets of the repository`);
    return faults;
}

variant(
    "test_every_change_planned",
    () => {
        expect(plannedFaults(workflow("plan.yml"), workflowTexts())).toEqual(
            [],
        );
    },
    () => {
        const texts = workflowTexts();
        const plan = workflow("plan.yml");
        const push = clone(plan);
        push.on = { push: null };
        expect(plannedFaults(push, texts).length).toBeGreaterThan(0);
        const ci = texts["ci.yml"] ?? "";
        expect(ci).toContain("      - plan\n");
        expect(
            plannedFaults(plan, {
                ...texts,
                "ci.yml": ci.replace("      - plan\n", ""),
            }),
            "a plan that no required job waits for blocks nothing",
        ).toContain("a red plan does not stop a merge");
        expect(
            plannedFaults(plan, {
                ...texts,
                "ci.yml": ci.replace("workflows/plan.yml", "workflows/x.yml"),
            }),
        ).toContain("a pull request starts no plan");
        const applying = clone(plan);
        (applying.jobs["plan"] as Job).environment = "apply";
        expect(plannedFaults(applying, texts).length).toBeGreaterThan(0);
        for (const fragment of ["pipeline:plan", "pipeline:comment-plan"]) {
            const changed = clone(plan);
            without(changed.jobs["plan"] as Job, fragment);
            expect(
                plannedFaults(changed, texts).length,
                fragment,
            ).toBeGreaterThan(0);
        }
        expect(
            plannedFaults(plan, {
                ...texts,
                "new.yml": "on:\n  pull_request_target:\n",
            }).length,
        ).toBeGreaterThan(0);
    },
);

// ---- What is applied is the plan that was approved --------------------------------------------

const AUTO_ENVIRONMENT =
    "${{ needs.plan.outputs.auto == 'true' && 'apply-auto' || 'apply' }}";

/** `jobs` are the jobs of the workflow that applies; `terragruntCall` the command the apply task runs, as it is recorded. */
export function approvedFaults(
    jobs: Record<string, Job>,
    terragruntCall: string,
): string[] {
    const faults: string[] = [];
    const applyJob = jobs["apply"] as Job;
    const planJob = jobs["plan"] as Job;
    if (needsOf(applyJob).join() !== "plan")
        faults.push("the apply does not wait for the plan of its run");
    // The Environment that waits for the maintainer, or, only when the gate of the plan job says
    // so (ADR-0021), the one that has no reviewer.
    if (applyJob.environment !== AUTO_ENVIRONMENT)
        faults.push("the apply does not wait for an approval");
    const gate = planJob.steps.filter((s) => s.id === "gate");
    if (
        gate.length !== 1 ||
        (gate[0]?.run ?? "").split(" -- ")[0] !== "mise run pipeline:gate"
    )
        faults.push("the choice of the approval is not made by the gate");
    if (planJob.outputs?.["auto"] !== "${{ steps.gate.outputs.auto }}")
        faults.push("the Environment is not chosen by the gate");
    if (planJob.environment !== "plan")
        faults.push("the plan is not made with the identity that only reads");
    // The plans come from the artifact of this same run: no other run is named.
    const downloads = applyJob.steps.filter((s) =>
        (s.uses ?? "").startsWith("actions/download-artifact@"),
    );
    const uploads = planJob.steps
        .filter((s) => (s.uses ?? "").startsWith("actions/upload-artifact@"))
        .map((s) => s.with?.["name"]);
    const withKeys = Object.keys(downloads[0]?.with ?? {}).toSorted();
    if (downloads.length !== 1 || withKeys.join() !== "name,path")
        faults.push("the plans applied are not the artifact of this run alone");
    else if (
        uploads.length !== 1 ||
        uploads[0] !== downloads[0]?.with?.["name"]
    )
        faults.push("the plans applied are not the ones this run saved");
    if (
        commands(applyJob).join("|") !==
        [
            "mise run pipeline:update-token-permissions",
            "mise run pipeline:apply",
            "mise run pipeline:handover",
        ].join("|")
    )
        faults.push("the apply runs something other than its three tasks");
    // The task applies saved plans and has no command that plans.
    if (
        terragruntCall.split(" -- ").slice(1).join(" -- ").includes("plan") ||
        !terragruntCall.includes("--out-dir") ||
        !terragruntCall.includes("-- apply -input=false")
    )
        faults.push("the task does not apply the saved plans as they are");
    return faults;
}

const stepOf = (job: Job, prefix: string): Step =>
    job.steps.find((s) => (s.uses ?? "").startsWith(prefix)) as Step;

async function recordedApplyCall(): Promise<string> {
    const f = fake();
    f.write(".cache/pipeline/artifact/units", "dns\n");
    f.write("dns/terragrunt.hcl");
    f.write(".cache/pipeline/artifact/plans/dns/tfplan.tfplan", "plan");
    await apply(f.context);
    return f.callsOf("terragrunt")[0] ?? "";
}

variant(
    "test_applied_plan_is_approved_plan",
    async () => {
        expect(
            approvedFaults(
                workflow("apply.yml").jobs,
                await recordedApplyCall(),
            ),
        ).toEqual([]);
    },
    async () => {
        const jobs = workflow("apply.yml").jobs;
        const call = await recordedApplyCall();
        const changed = (
            change: (copied: Record<string, Job>) => void,
        ): string[] => {
            const copied = clone(jobs);
            change(copied);
            return approvedFaults(copied, call);
        };
        expect(
            changed((c) => delete (c["apply"] as Job).needs).length,
        ).toBeGreaterThan(0);
        expect(
            changed((c) => delete (c["apply"] as Job).environment).length,
        ).toBeGreaterThan(0);
        expect(
            changed((c) => ((c["apply"] as Job).environment = "apply-auto"))
                .length,
        ).toBeGreaterThan(0);
        expect(
            changed(
                (c) =>
                    ((c["plan"] as Job).steps = (c["plan"] as Job).steps.filter(
                        (s) => s.id !== "gate",
                    )),
            ).length,
        ).toBeGreaterThan(0);
        expect(
            changed((c) => ((c["plan"] as Job).environment = "apply")).length,
        ).toBeGreaterThan(0);
        expect(
            changed((c) => {
                const download = stepOf(
                    c["apply"] as Job,
                    "actions/download-artifact@",
                );
                download.with = { ...download.with, "run-id": "1" };
            }).length,
        ).toBeGreaterThan(0);
        expect(
            changed((c) => {
                const upload = stepOf(
                    c["plan"] as Job,
                    "actions/upload-artifact@",
                );
                upload.with = { ...upload.with, name: "other" };
            }).length,
        ).toBeGreaterThan(0);
        expect(
            changed((c) =>
                (c["apply"] as Job).steps.push({
                    run: "mise run pipeline:plan",
                }),
            ).length,
        ).toBeGreaterThan(0);
        expect(
            approvedFaults(jobs, `${call} && terragrunt run --all -- plan`)
                .length,
        ).toBeGreaterThan(0);
        expect(
            approvedFaults(
                jobs,
                call.replace("-- apply -input=false", "-- apply"),
            ).length,
        ).toBeGreaterThan(0);
    },
);

// ---- Two applies never overlap ----------------------------------------------------------------

export function overlapFaults(found: Record<string, Workflow>): string[] {
    const faults: string[] = [];
    if (
        JSON.stringify(found["apply.yml"]?.concurrency) !==
        JSON.stringify({ group: "apply", "cancel-in-progress": false })
    )
        faults.push("applies are not run one at a time, each to its end");
    // No other workflow enters the Environment that can change resources.
    for (const [name, loaded] of Object.entries(found)) {
        if (name === "apply.yml") continue;
        for (const [job, definition] of Object.entries(loaded.jobs))
            if (definition.environment === "apply")
                faults.push(`${name}: ${job} can change resources`);
    }
    return faults;
}

variant(
    "test_no_overlapping_apply",
    () => {
        expect(overlapFaults(workflows())).toEqual([]);
    },
    () => {
        const found = workflows();
        const cancel = clone(found);
        (cancel["apply.yml"] as Workflow).concurrency = {
            group: "apply",
            "cancel-in-progress": true,
        };
        expect(overlapFaults(cancel).length).toBeGreaterThan(0);
        const none = clone(found);
        delete (none["apply.yml"] as Workflow).concurrency;
        expect(overlapFaults(none).length).toBeGreaterThan(0);
        const other = clone(found);
        ((other["drift.yml"] as Workflow).jobs["drift"] as Job).environment =
            "apply";
        expect(overlapFaults(other).length).toBeGreaterThan(0);
    },
);

// ---- Drift is reported ------------------------------------------------------------------------

export function driftFaults(drift: Workflow): string[] {
    const faults: string[] = [];
    const schedule = ((drift.on["schedule"] ?? []) as { cron: string }[]).map(
        (e) => e.cron.split(/\s+/),
    );
    // At least once a day: every day of the month, every month, every weekday.
    if (!schedule.some((cron) => cron.slice(2).join() === "*,*,*"))
        faults.push("the check does not run every day");
    const job = drift.jobs["drift"] as Job;
    if (job.environment !== "plan")
        faults.push("the check is not made with the identity that only reads");
    if (!commands(job).includes("mise run pipeline:plan"))
        faults.push("not every unit is planned");
    if (!actions(job).includes("google-github-actions/auth"))
        faults.push("the job does not sign in by federation");
    // The summary leaves the job that reads, as an artifact and nothing else, and a second job, with
    // the App that proposes updates, records it in a pull request.
    const report: Job = drift.jobs["report"] ?? { steps: [] };
    if (needsOf(report).join() !== "drift")
        faults.push("the pull request is not written after the comparison");
    if (report.environment !== "updates")
        faults.push(
            "the pull request is not written with the App of the updates",
        );
    if (
        !commands(report).some(
            (c) =>
                c.includes("drift-report") &&
                c.includes(".cache/pipeline/summary.md"),
        )
    )
        faults.push(
            "a difference is not recorded as a pull request holding the summary",
        );
    // Only the plan decides: a later step of the job that fails (the search of the logs) is no
    // difference of the resources.
    const condition = String(report.if ?? "");
    if (
        condition.includes("needs.drift.result") ||
        !condition.includes("needs.drift.outputs.plan")
    )
        faults.push("a step other than the plan makes a failure a drift");
    const asked = report.steps
        .filter((s) => (s.uses ?? "").includes("create-github-app-token"))
        .flatMap((s) => Object.keys(s.with ?? {}))
        .filter((k) => k.startsWith("permission-"))
        .toSorted();
    if (asked.join() !== "permission-contents,permission-pull-requests")
        faults.push(
            `the token of the pull request asks for ${JSON.stringify(asked)}`,
        );
    if (report.permissions?.["id-token"])
        faults.push(
            "the job that writes the pull request signs in to the cloud",
        );
    return faults;
}

const jobOf = (w: Workflow, name: string): Job => w.jobs[name] as Job;

variant(
    "test_drift_reported",
    () => {
        expect(driftFaults(workflow("drift.yml"))).toEqual([]);
    },
    () => {
        const drift = workflow("drift.yml");
        const changed = (change: (copied: Workflow) => void): string[] => {
            const copied = clone(drift);
            change(copied);
            return driftFaults(copied);
        };
        const cases: ((w: Workflow) => void)[] = [
            (w) => (w.on["schedule"] = [{ cron: "17 4 * * 1" }]),
            (w) => delete w.on["schedule"],
            (w) => (jobOf(w, "drift").environment = "apply"),
            (w) => without(jobOf(w, "drift"), "pipeline:plan"),
            (w) => without(jobOf(w, "report"), "drift-report"),
            (w) => delete w.jobs["report"],
            (w) => (jobOf(w, "report").environment = "plan"),
            (w) => (jobOf(w, "report").needs = "other"),
            (w) =>
                (jobOf(w, "drift").steps = jobOf(w, "drift").steps.filter(
                    (s) =>
                        !(s.uses ?? "").includes("google-github-actions/auth"),
                )),
            (w) =>
                (jobOf(w, "report").if =
                    "always() && needs.drift.result == 'failure'"),
            (w) => {
                const step = jobOf(w, "report").steps.find((s) =>
                    (s.uses ?? "").includes("create-github-app-token"),
                ) as Step;
                step.with = { ...step.with, "permission-issues": "write" };
            },
        ];
        cases.forEach((change, index) =>
            expect(changed(change).length, String(index)).toBeGreaterThan(0),
        );
    },
);

// ---- Credentials handed over, token permissions -----------------------------------------------

export function handoverFaults(
    lines: readonly string[],
    credentials: ReadonlySet<string>,
    applyJob: Job,
): string[] {
    const faults: string[] = [];
    for (const line of lines) {
        const fields = line
            .trim()
            .split(/\s+/)
            .filter((f) => f !== "");
        if (fields.length === 0 || (fields[0] ?? "").startsWith("#")) continue;
        if (![3, 4].includes(fields.length))
            faults.push(
                `${JSON.stringify(line)}: not a credential, a repository, an environment`,
            );
        else if (!credentials.has(fields[0] ?? ""))
            faults.push(
                `${fields[0] ?? ""}: not a credential of the identity that applies`,
            );
    }
    const run = commands(applyJob);
    if (!run.includes("mise run pipeline:handover"))
        faults.push("the job that applies hands nothing over");
    else if (
        run.indexOf("mise run pipeline:handover") <
        run.indexOf("mise run pipeline:apply")
    )
        faults.push("the handover comes before the apply");
    return faults;
}

const applyCredentials = (): Set<string> =>
    new Set(
        readdirSync(join(infrastructure, "secrets/apply"))
            .filter((n) => n.endsWith(".enc.yaml"))
            .map((n) => n.replace(/\.enc\.yaml$/, "")),
    );
const handoverLines = (): string[] =>
    readFileSync(join(infrastructure, "secrets/handovers"), "utf8").split("\n");

variant(
    "test_credentials_handed_over_by_the_pipeline",
    () => {
        const job = workflow("apply.yml").jobs["apply"] as Job;
        expect(
            handoverFaults(handoverLines(), applyCredentials(), job),
        ).toEqual([]);
        // The task prints and writes no value: what it sends goes through the standard input of the call.
        const text = source("handover.ts");
        expect(text).not.toContain("--body");
        expect(text).not.toMatch(/console\.log\([^)]*value/);
    },
    () => {
        const lines = handoverLines();
        const job = clone(workflow("apply.yml").jobs["apply"] as Job);
        const known = applyCredentials();
        expect(
            handoverFaults(
                [...lines, "NOT_A_CREDENTIAL anima promote"],
                known,
                job,
            ).length,
        ).toBeGreaterThan(0);
        expect(
            handoverFaults(
                [...lines, "ONLY_TWO fields"],
                new Set([...known, "ONLY_TWO"]),
                job,
            ).length,
        ).toBeGreaterThan(0);
        expect(handoverFaults(lines, new Set(), job).length).toBeGreaterThan(0);
        without(job, "pipeline:handover");
        expect(handoverFaults(lines, known, job).length).toBeGreaterThan(0);
    },
);

export function tokenPermissionListFaults(
    lines: readonly string[],
    applyJob: Job,
): string[] {
    const faults: string[] = [];
    for (const line of lines) {
        const fields = line
            .trim()
            .split(/\s+/)
            .filter((f) => f !== "");
        if (fields.length === 0 || (fields[0] ?? "").startsWith("#")) continue;
        if (!["plan", "apply"].includes(fields[0] ?? "") || fields.length < 2)
            faults.push(
                `${JSON.stringify(line)}: not a token of the pipeline and a permission`,
            );
    }
    const run = commands(applyJob);
    if (!run.includes("mise run pipeline:update-token-permissions"))
        faults.push("the job that applies gives no permission");
    else if (
        run.indexOf("mise run pipeline:update-token-permissions") >
        run.indexOf("mise run pipeline:apply")
    )
        faults.push("the permissions come after the apply");
    return faults;
}

variant(
    "test_token_permissions_given_by_the_pipeline_workflow",
    () => {
        const lines = readFileSync(
            join(infrastructure, "secrets/token-permissions"),
            "utf8",
        ).split("\n");
        expect(
            tokenPermissionListFaults(
                lines,
                workflow("apply.yml").jobs["apply"] as Job,
            ),
        ).toEqual([]);
    },
    () => {
        const lines = readFileSync(
            join(infrastructure, "secrets/token-permissions"),
            "utf8",
        ).split("\n");
        const job = clone(workflow("apply.yml").jobs["apply"] as Job);
        expect(
            tokenPermissionListFaults(
                [...lines, "someone Workers Scripts Write"],
                job,
            ).length,
        ).toBeGreaterThan(0);
        expect(
            tokenPermissionListFaults([...lines, "apply"], job).length,
        ).toBeGreaterThan(0);
        without(job, "pipeline:update-token-permissions");
        expect(tokenPermissionListFaults(lines, job).length).toBeGreaterThan(0);
    },
);

// ---- R48 the Apps, R49 the merge settings -----------------------------------------------------

const OURS = [
    "name",
    "url",
    "description",
    "public",
    "hook_attributes",
    "default_permissions",
    "default_events",
];
const THEIRS = ["name", "owner", "default_permissions", "default_events"];

export function appsViolations(
    files: Record<string, Record<string, unknown>>,
    planSource: string,
): string[] {
    const found: string[] = [];
    for (const [file, manifest] of Object.entries(files)) {
        const keys = Object.keys(manifest);
        const base = "owner" in manifest ? THEIRS : OURS;
        // An App left with no installation says so; the plan then compares no installation.
        const expected = new Set([
            ...base,
            ...("installed" in manifest ? ["installed"] : []),
        ]);
        const different = [...new Set([...keys, ...expected])]
            .filter((k) => keys.includes(k) !== expected.has(k))
            .toSorted();
        if (different.length > 0)
            found.push(`${file}: keys ${JSON.stringify(different)}`);
        // The plan finds an App by its slug, which GitHub makes from the name: lower case, any run of other characters a hyphen.
        if (
            file.replace(/\.json$/, "") !==
            String(manifest["name"] ?? "")
                .toLowerCase()
                .replace(/[^a-z0-9]+/g, "-")
        )
            found.push(`${file}: not named after its App`);
    }
    if (!planSource.includes("checkApps"))
        found.push("the plan does not compare the Apps");
    return found;
}

const manifests = (
    directory: string,
): Record<string, Record<string, unknown>> =>
    Object.fromEntries(
        readdirSync(directory)
            .filter((n) => n.endsWith(".json"))
            .toSorted()
            .map((n) => [
                n,
                JSON.parse(readFileSync(join(directory, n), "utf8")) as Record<
                    string,
                    unknown
                >,
            ]),
    );

variant(
    "test_github_apps_from_manifests",
    () => {
        const files = manifests(join(infrastructure, "apps"));
        expect(Object.keys(files).length).toBeGreaterThan(0);
        expect(appsViolations(files, source("plan.ts"))).toEqual([]);
    },
    () => {
        const files = {
            "other.json": { name: "cocreiamo-x", default_permissions: {} },
        };
        expect(appsViolations(files, "terragrunt run --all")).toHaveLength(3);
    },
);

const MERGE_SETTINGS = [
    "allow_squash_merge",
    "allow_merge_commit",
    "allow_rebase_merge",
    "allow_auto_merge",
    "delete_branch_on_merge",
    "allow_update_branch",
    "squash_merge_commit_title",
    "squash_merge_commit_message",
    "merge_commit_title",
    "merge_commit_message",
    "web_commit_signoff_required",
];
// Declared only for a repository that sets it: the others keep what the platform has.
const OPTIONAL_SETTINGS = ["has_issues"];

export function mergeSettingsViolations(
    settingsByName: Record<string, Record<string, unknown>>,
    unitHcl: string,
    resources: string,
    taskSources: readonly string[],
): string[] {
    const found: string[] = [];
    for (const [name, settings] of Object.entries(settingsByName)) {
        const keys = Object.keys(settings).filter(
            (k) => !OPTIONAL_SETTINGS.includes(k),
        );
        const different = [...new Set([...keys, ...MERGE_SETTINGS])]
            .filter((k) => keys.includes(k) !== MERGE_SETTINGS.includes(k))
            .toSorted();
        if (different.length > 0)
            found.push(`${name}: settings ${JSON.stringify(different)}`);
    }
    if (!unitHcl.includes("repositories.json"))
        found.push("the bootstrap does not read the file");
    for (const setting of [...MERGE_SETTINGS, ...OPTIONAL_SETTINGS])
        if (!resources.includes(`each.value.${setting}`))
            found.push(`the bootstrap does not set ${setting}`);
    for (const task of taskSources)
        if (task.includes("merge-settings"))
            found.push("a task of the pipeline still runs the removed script");
    return found;
}

variant(
    "test_merge_settings_as_code",
    () => {
        const settings = JSON.parse(
            readFileSync(join(infrastructure, "repositories.json"), "utf8"),
        ) as Record<string, Record<string, unknown>>;
        expect(Object.keys(settings).length).toBeGreaterThan(0);
        expect(
            mergeSettingsViolations(
                settings,
                readFileSync(
                    join(infrastructure, "bootstrap/terragrunt.hcl"),
                    "utf8",
                ),
                readFileSync(
                    join(infrastructure, "bootstrap/merge-settings.tf"),
                    "utf8",
                ),
                [source("plan.ts"), source("apply.ts")],
            ),
        ).toEqual([]);
    },
    () => {
        const found = mergeSettingsViolations(
            { x: { allow_auto_merge: true } },
            "inputs = {}\n",
            "resource {}\n",
            ['"$(dirname "$0")/merge-settings"'],
        );
        expect(found.length).toBeGreaterThan(3);
    },
);

// ---- The required check is never skipped ------------------------------------------------------

export function skippableFaults(
    required: ReadonlySet<string>,
    found: Record<string, Workflow>,
): string[] {
    const faults: string[] = [];
    const seen = new Set<string>();
    for (const [file, loaded] of Object.entries(found)) {
        for (const [identifier, job] of Object.entries(loaded.jobs)) {
            const name = job.name ?? identifier;
            if (!required.has(name)) continue;
            seen.add(name);
            // `always()` runs the job whatever came before, so it never skips it.
            if (
                "if" in job &&
                !["always()", "${{ always() }}"].includes(String(job.if).trim())
            )
                faults.push(
                    `${file}: the required check ${name} can be skipped`,
                );
        }
    }
    return [
        ...faults,
        ...[...required]
            .filter((n) => !seen.has(n))
            .map((n) => `${n}: required, and no job reports it`),
    ];
}

function requiredChecks(): Set<string> {
    const rules = readFileSync(
        join(infrastructure, "source-control/rules.tf"),
        "utf8",
    );
    const listed =
        /cocreiamo-main = \{[\s\S]*?checks\s+=\s+\[([\s\S]*?)\]/.exec(
            rules,
        )?.[1] ?? "";
    return new Set([...listed.matchAll(/"([^"]+)"/g)].map((m) => m[1] ?? ""));
}

variant(
    "test_required_check_never_skipped",
    () => {
        const required = requiredChecks();
        expect(required.size, "no required check found").toBeGreaterThan(0);
        expect(skippableFaults(required, workflows())).toEqual([]);
    },
    () => {
        const required = requiredChecks();
        const found = workflows();
        const skipped = clone(found);
        ((skipped["ci.yml"] as Workflow).jobs["required"] as Job).if =
            "github.event_name == 'push'";
        expect(skippableFaults(required, skipped).length).toBeGreaterThan(0);
        expect(
            skippableFaults(
                new Set([...required, "A check nobody runs"]),
                found,
            ).length,
        ).toBeGreaterThan(0);
    },
);

// ---- The list of doors ------------------------------------------------------------------------

function declaredTypes(): Set<string> {
    const found = new Set<string>();
    const walk = (directory: string): void => {
        for (const entry of readdirSync(directory, { withFileTypes: true })) {
            if (
                [".cache", ".claude", "node_modules", "tools"].includes(
                    entry.name,
                )
            )
                continue;
            const path = join(directory, entry.name);
            if (entry.isDirectory()) walk(path);
            else if (entry.name.endsWith(".tf"))
                for (const m of readFileSync(path, "utf8").matchAll(
                    /^resource "([a-z0-9_]+)"/gm,
                ))
                    found.add(m[1] ?? "");
        }
    };
    walk(infrastructure);
    return found;
}

variant(
    "test_every_resource_type_of_the_code_is_classified_once",
    () => {
        const doors = loadDoors(join(infrastructure, "doors.toml"));
        const reversible = new Set(doors.reversible);
        const door = new Set(Object.keys(doors.doors));
        expect([...reversible].filter((t) => door.has(t))).toEqual([]);
        expect(
            [...declaredTypes()].filter(
                (t) => !reversible.has(t) && !door.has(t),
            ),
        ).toEqual([]);
        expect(
            Object.values(doors.doors).every((why) => why !== ""),
            "a door says what makes it irreversible",
        ).toBe(true);
    },
    () => {
        const doors = loadDoors(join(infrastructure, "doors.toml"));
        expect(typeClass("a_type_nobody_listed", doors)).toBe("unknown");
        expect(declaredTypes().has("a_type_nobody_listed")).toBe(false);
    },
);

variant(
    "test_the_reviewer_named_in_the_list_is_an_app_of_this_repository",
    () => {
        const doors = loadDoors(join(infrastructure, "doors.toml"));
        expect(
            existsSync(
                join(
                    infrastructure,
                    "apps",
                    `${doors.verdict.reviewer_app}.json`,
                ),
            ),
        ).toBe(true);
    },
    () => {
        expect(
            existsSync(join(infrastructure, "apps", "no-such-app.json")),
        ).toBe(false);
    },
);

variant(
    "test_the_control_files_of_the_doors_include_the_code_the_apply_runs_from",
    () => {
        const doors = loadDoors(join(infrastructure, "doors.toml"));
        expect(doors.control.paths).toContain("tools/src/**");
    },
    () => {
        expect(
            loadDoors(join(infrastructure, "doors.toml")).control.paths,
        ).not.toContain("mise-tasks/pipeline/**");
    },
);

// ---- Every sealed log has a rule that encrypts it ---------------------------------------------

/** The names given to `seal` whose log path no creation rule of SOPS matches: such a log is dropped, not kept (the audit log of the edge platform, 2026-12-06 to 2026-12-08). */
export function unsealable(
    texts: readonly string[],
    rules: readonly RegExp[],
): string[] {
    const names = new Set(
        texts.flatMap((text) =>
            [
                ...text.matchAll(
                    /\bseal\(\s*\w+(?:\.\w+)*\s*,\s*"([a-z0-9-]+)"\s*\)/g,
                ),
            ].map((m) => m[1] ?? ""),
        ),
    );
    return [...names]
        .filter(
            (n) => !rules.some((r) => r.test(`.cache/pipeline/log/${n}.log`)),
        )
        .toSorted();
}

function sourcesOfTheTasks(): string[] {
    const found: string[] = [];
    const walk = (directory: string): void => {
        for (const entry of readdirSync(directory, { withFileTypes: true })) {
            const path = join(directory, entry.name);
            if (entry.isDirectory()) walk(path);
            else if (entry.name.endsWith(".ts"))
                found.push(readFileSync(path, "utf8"));
        }
    };
    walk(join(infrastructure, "tools/src"));
    return found;
}

const sopsRules = (): RegExp[] =>
    [
        ...readFileSync(join(infrastructure, ".sops.yaml"), "utf8").matchAll(
            /path_regex: (\S+)/g,
        ),
    ].map((m) => new RegExp(`^${m[1] ?? ""}`));

variant(
    "test_every_sealed_log_has_a_creation_rule",
    () => {
        const texts = sourcesOfTheTasks();
        expect(unsealable(texts, sopsRules())).toEqual([]);
        expect(texts.join()).toContain('seal(context, "plan")');
    },
    () => {
        const rules = [/^\.cache\/pipeline\/log\/[a-z]+\.log$/];
        expect(unsealable(['seal(context, "edge-audit")'], rules)).toEqual([
            "edge-audit",
        ]);
        expect(unsealable(['seal(context, "plan")'], rules)).toEqual([]);
    },
);

// ---- Every task runs a command that exists ----------------------------------------------------

/** The commands a task of the folder runs that are not there. */
export function missingCommands(
    tasks: Record<string, string | string[]>,
    has: (path: string) => boolean,
): string[] {
    return Object.entries(tasks).flatMap(([name, run]) =>
        (Array.isArray(run) ? run : [run])
            .flatMap((line) =>
                [
                    ...line.matchAll(/node (tools\/src\/bin\/[a-z0-9-]+\.ts)/g),
                ].map((m) => m[1] ?? ""),
            )
            .filter((path) => !has(path))
            .map((path) => `${name} runs ${path}`),
    );
}

variant(
    "test_every_script_a_pipeline_task_calls_beside_it_exists",
    () => {
        const mise = parseTomlText(
            "mise.toml",
            readFileSync(join(infrastructure, "mise.toml"), "utf8"),
        ) as {
            tasks?: Record<string, { run?: string | string[] }>;
        };
        const tasks = Object.fromEntries(
            Object.entries(mise.tasks ?? {}).flatMap(([name, task]) =>
                task.run === undefined ? [] : [[name, task.run] as const],
            ),
        );
        expect(
            Object.keys(tasks).filter((n) => n.startsWith("pipeline:")).length,
        ).toBeGreaterThan(5);
        expect(
            missingCommands(tasks, (path) =>
                existsSync(
                    join(infrastructure, "tools", path.replace(/^tools\//, "")),
                ),
            ),
            "a task runs a command that is not there",
        ).toEqual([]);
    },
    () => {
        expect(
            missingCommands(
                { "pipeline:plan": "node tools/src/bin/gone.ts" },
                () => false,
            ),
        ).toEqual(["pipeline:plan runs tools/src/bin/gone.ts"]);
    },
);

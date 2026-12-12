// Guard checks of the GitHub workflows of a repository: what no workflow may do, and what an agent
// workflow must do (the requirements named workflows-* and agent-jobs-* of requirements/).
//
// A workflow is read by a YAML reader; a file it cannot read is a fault: nothing is assumed about it.
// An agent workflow is a file `.github/workflows/agent-*.yml`; its jobs read the kill switch, the
// repository variable AGENTS_ENABLED.
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { basename, join } from "node:path";

import { parseYamlText } from "../../../core/src/load.ts";

export const AGENT_PREFIX = "agent-";
export const KILL_SWITCH = "vars.AGENTS_ENABLED == 'true'";
const PULL_REQUEST_TRIGGERS = new Set([
    "pull_request",
    "pull_request_review",
    "pull_request_review_comment",
]);
// The runners of decision 2026-11-28-no-own-or-larger-runners-for-now: the one place to change.
export const STANDARD_RUNNERS = ["ubuntu-24.04", "ubuntu-26.04"];
// The first step of every job that runs steps: the audit of its network use and of its process.
const HARDEN_RUNNER = "step-security/harden-runner@";
const EGRESS_POLICIES = ["audit", "block"];
// Where the organization lists the actions its repositories may use; the owners GitHub owns need no entry.
export const ALLOWED_LIST = "infrastructure/source-control/organization.tf";
const GITHUB_OWNED = new Set(["actions", "github"]);
// The job that the rule of main requires (rules.tf of infrastructure names it).
const REQUIRED_JOB = "required";

type Mapping = Record<string, unknown>;
const isMapping = (v: unknown): v is Mapping =>
    typeof v === "object" && v !== null && !Array.isArray(v);

/** A workflow, as its YAML holds it. */
export type Document = Mapping;

export class Unreadable extends Error {}

export function load(name: string, text: string): Document {
    let document: unknown;
    try {
        document = parseYamlText(name, text);
    } catch (error) {
        throw new Unreadable((error as Error).message, { cause: error });
    }
    if (!isMapping(document)) throw new Unreadable("not a mapping");
    return document;
}

export function triggers(document: Document): Set<string> {
    const on = document["on"];
    if (isMapping(on)) return new Set(Object.keys(on));
    if (Array.isArray(on)) return new Set(on.map(String));
    if (typeof on === "string")
        return new Set(
            on
                .replace(/^\[|\]$/g, "")
                .split(",")
                .map((t) => t.trim())
                .filter(Boolean),
        );
    return new Set();
}

function jobsOf(document: Document): [string, unknown][] {
    const jobs = document["jobs"];
    return isMapping(jobs) ? Object.entries(jobs) : [];
}

function stepsOf(job: unknown): Mapping[] {
    const steps = isMapping(job) ? job["steps"] : undefined;
    return Array.isArray(steps) ? steps.filter(isMapping) : [];
}

function stringsIn(value: unknown): string[] {
    if (typeof value === "string") return [value];
    if (Array.isArray(value)) return value.flatMap(stringsIn);
    if (isMapping(value))
        return Object.entries(value).flatMap(([k, v]) => [k, ...stringsIn(v)]);
    return [];
}

const text = (value: unknown): string =>
    value === undefined || value === null ? "" : String(value);
const isAgentWorkflow = (name: string): boolean =>
    basename(name).startsWith(AGENT_PREFIX);

type Guard = (name: string, document: Document) => string[];

/** A shell that runs with pipefail: `bash` alone (the vendor runs it as `bash --noprofile --norc -eo pipefail {0}`) or one that names the option. */
const lacksPipefail = (shell: unknown): boolean => {
    const named = text(shell).trim();
    return named !== "bash" && !named.includes("pipefail");
};

const defaultShell = (holder: unknown): unknown => {
    const defaults = isMapping(holder) ? holder["defaults"] : undefined;
    const run = isMapping(defaults) ? defaults["run"] : undefined;
    return isMapping(run) ? run["shell"] : undefined;
};

/** A step with no `shell:` runs as `bash -e {0}`, without pipefail: so a workflow declares `bash` for every step, and no job or step names a shell without pipefail. */
const shell: Guard = (name, document) => {
    const faults: string[] = [];
    if (defaultShell(document) !== "bash")
        faults.push(`${name}: no \`defaults: run: shell: bash\` at the top`);
    for (const [id, job] of jobsOf(document)) {
        const declared = defaultShell(job);
        if (declared !== undefined && lacksPipefail(declared))
            faults.push(
                `${name}: job ${id} sets a default shell without pipefail`,
            );
        for (const step of stepsOf(job))
            if ("shell" in step && lacksPipefail(step["shell"]))
                faults.push(
                    `${name}: job ${id} has a step with a shell without pipefail`,
                );
    }
    return faults;
};

function holdsSecrets(job: Mapping): boolean {
    if ("environment" in job || "secrets" in job) return true;
    return stringsIn(job).some((s) => /secrets\.(?!GITHUB_TOKEN\b)/.test(s));
}

/** A job of an agent workflow that holds a secret reads the default branch or nothing. */
const agentCheckout: Guard = (name, document) => {
    if (!isAgentWorkflow(name)) return [];
    const fromPullRequest = [...triggers(document)].some((t) =>
        PULL_REQUEST_TRIGGERS.has(t),
    );
    const allowedRef = "${{ github.event.repository.default_branch }}";
    const faults: string[] = [];
    for (const [id, job] of jobsOf(document)) {
        if (!isMapping(job) || !holdsSecrets(job)) continue;
        for (const step of stepsOf(job)) {
            if (!text(step["uses"]).startsWith("actions/checkout@")) continue;
            const withValue = isMapping(step["with"]) ? step["with"] : {};
            if (fromPullRequest)
                faults.push(
                    `${name}: job ${id} holds a secret and checks out on a pull request`,
                );
            else if (
                "repository" in withValue ||
                (withValue["ref"] !== undefined &&
                    withValue["ref"] !== null &&
                    withValue["ref"] !== allowedRef)
            )
                faults.push(
                    `${name}: job ${id} holds a secret and checks out another ref`,
                );
        }
    }
    return faults;
};

const killSwitch: Guard = (name, document) => {
    if (!isAgentWorkflow(name)) return [];
    return jobsOf(document)
        .filter(
            ([, job]) =>
                !isMapping(job) || !text(job["if"]).includes(KILL_SWITCH),
        )
        .map(([id]) => `${name}: job ${id} does not read the kill switch`);
};

/** A job that runs a machine names a standard hosted runner; a reusable call has none. */
const hostedRunner: Guard = (name, document) => {
    const faults: string[] = [];
    for (const [id, job] of jobsOf(document)) {
        if (!isMapping(job) || "uses" in job) continue;
        const runner = job["runs-on"];
        if (typeof runner !== "string" || !STANDARD_RUNNERS.includes(runner))
            faults.push(
                `${name}: job ${id} runs on ${runner === undefined ? "None" : `'${text(runner)}'`}, not one of (${STANDARD_RUNNERS.map((r) => `'${r}'`).join(", ")}); a larger or own runner needs a decision`,
            );
    }
    return faults;
};

/** The workflow of the required check runs for pull requests and the merge queue, and its required job runs whatever the jobs it needs did. */
const mergeQueue: Guard = (name, document) => {
    const job = jobsOf(document).find(([id]) => id === REQUIRED_JOB)?.[1];
    if (!isMapping(job)) return [];
    const faults = ["pull_request", "merge_group"]
        .filter((event) => !triggers(document).has(event))
        .map((event) => `${name}: the required check does not run on ${event}`);
    if (text(job["if"]).trim() !== "always()")
        faults.push(
            `${name}: job ${REQUIRED_JOB} can be skipped; give it if: always()`,
        );
    return faults;
};

/** A job that enables auto-merge runs only for a pull request that is ready, from this repository, not the update bot's and not held. */
const AUTO_MERGE_ACTION = "peter-evans/enable-pull-request-automerge@";
const AUTO_MERGE_CONDITIONS = [
    "github.event.pull_request.draft == false",
    "github.event.pull_request.head.repo.full_name == github.repository",
    "github.event.pull_request.user.login != 'renovate[bot]'",
    "!startsWith(github.event.pull_request.head.ref, 'renovate/')",
    "!contains(github.event.pull_request.labels.*.name, 'hold')",
];
const autoMerge: Guard = (name, document) =>
    jobsOf(document)
        .filter(([, job]) =>
            stepsOf(job).some((step) =>
                text(step["uses"]).startsWith(AUTO_MERGE_ACTION),
            ),
        )
        .flatMap(([id, job]) =>
            AUTO_MERGE_CONDITIONS.filter(
                (condition) =>
                    !text(isMapping(job) ? job["if"] : undefined).includes(
                        condition,
                    ),
            ).map(
                (condition) =>
                    `${name}: job ${id} enables auto-merge without requiring ${condition}`,
            ),
        );

/** A job that runs steps starts with the runner hardening, its egress policy named. */
const hardenedRunner: Guard = (name, document) => {
    const faults: string[] = [];
    for (const [id, job] of jobsOf(document)) {
        const first = stepsOf(job)[0];
        if (first === undefined) continue;
        const configuration = first["with"];
        const policy = isMapping(configuration)
            ? configuration["egress-policy"]
            : undefined;
        if (!text(first["uses"]).startsWith(HARDEN_RUNNER))
            faults.push(
                `${name}: job ${id} does not start with ${HARDEN_RUNNER.slice(0, -1)}`,
            );
        else if (
            typeof policy !== "string" ||
            !EGRESS_POLICIES.includes(policy)
        )
            faults.push(
                `${name}: job ${id} gives the runner hardening no egress-policy of (${EGRESS_POLICIES.map((p) => `'${p}'`).join(", ")})`,
            );
    }
    return faults;
};

/** The patterns of the organization's list of allowed actions, from the text of its unit. */
export function allowedPatterns(content: string): string[] {
    const block = /patterns_allowed\s*=\s*\[([\s\S]*?)\]/.exec(content);
    return block === null
        ? []
        : [...(block[1] ?? "").matchAll(/"([^"]+)"/g)].map((m) => m[1] ?? "");
}

/** Every `uses` that names an action of a repository: not a local path, not an image. */
function usedActions(value: unknown): string[] {
    if (Array.isArray(value)) return value.flatMap(usedActions);
    if (!isMapping(value)) return [];
    return Object.entries(value).flatMap(([key, item]) =>
        key === "uses" && typeof item === "string"
            ? item.startsWith("./") || item.startsWith("docker://")
                ? []
                : [item.trim()]
            : usedActions(item),
    );
}

function globMatch(pattern: string, value: string): boolean {
    const source = pattern
        .toLowerCase()
        .replace(/[.+^${}()|\\]/g, "\\$&")
        .replace(/\*/g, ".*")
        .replace(/\?/g, ".")
        .replace(/\[/g, "\\[");
    return new RegExp(`^${source}$`, "s").test(value.toLowerCase());
}

/** An action that no pattern of the organization's list allows, and no GitHub-owned owner. */
function allowedActionFaults(
    name: string,
    document: Document,
    patterns: readonly string[],
): string[] {
    const faults: string[] = [];
    for (const action of [...new Set(usedActions(document))].toSorted()) {
        if (GITHUB_OWNED.has((action.split("/")[0] ?? "").toLowerCase()))
            continue;
        if (!patterns.some((p) => globMatch(p, action)))
            faults.push(
                `${name}: ${action.split("@")[0]} is not on the organization's list of allowed actions; add \`owner/repo@*\` to patterns_allowed in ${ALLOWED_LIST}`,
            );
    }
    return faults;
}

const REPORTER = "scheduled-failure.yml";
const HEARTBEAT = "heartbeat.yml";
const HEARTBEAT_STEP = "mise run pipeline:heartbeat";

const needsOf = (job: Mapping): Set<string> => {
    const needs = job["needs"];
    if (typeof needs === "string") return new Set([needs]);
    return new Set(Array.isArray(needs) ? needs.map(String) : []);
};

const callersOf = (document: Document, file: string): [string, Mapping][] =>
    jobsOf(document).filter(
        (entry): entry is [string, Mapping] =>
            isMapping(entry[1]) && text(entry[1]["uses"]).endsWith(`/${file}`),
    );

/** A workflow with a schedule has a job that calls the one workflow that opens the work record of a failed run; it waits for every other job and runs whatever they did, for the schedule only. */
const scheduledFailure: Guard = (name, document) => {
    if (!triggers(document).has("schedule") || name === REPORTER) return [];
    const callers = callersOf(document, REPORTER);
    if (callers.length === 0)
        return [
            `${name}: runs on a schedule and has no job that calls ${REPORTER}, so a failed scheduled run opens no work record`,
        ];
    const faults: string[] = [];
    const jobs = jobsOf(document).map(([id]) => id);
    for (const [id, job] of callers) {
        const missing = jobs.filter(
            (other) =>
                !callers.some(([c]) => c === other) && !needsOf(job).has(other),
        );
        if (missing.length > 0)
            faults.push(
                `${name}: job ${id} does not wait for ${missing.join(", ")}`,
            );
        const condition = text(job["if"]);
        for (const part of [
            "always()",
            "github.event_name == 'schedule'",
            "failure",
        ])
            if (!condition.includes(part))
                faults.push(`${name}: the if of job ${id} lacks ${part}`);
    }
    return faults;
};

/** A workflow with a schedule tells a heartbeat at the end of a run that went well: a job that calls the one workflow that pings, waits for every other job, names its own check and runs for the schedule only when a job succeeded and none failed; or the step of the platform's own heartbeat. */
const scheduledHeartbeat: Guard = (name, document) => {
    if (
        !triggers(document).has("schedule") ||
        name === REPORTER ||
        name === HEARTBEAT
    )
        return [];
    for (const [, job] of jobsOf(document))
        if (stepsOf(job).some((s) => text(s["run"]).includes(HEARTBEAT_STEP)))
            return [];
    const callers = callersOf(document, HEARTBEAT);
    if (callers.length === 0)
        return [
            `${name}: runs on a schedule and tells no heartbeat, so a schedule that stops is not noticed`,
        ];
    const faults: string[] = [];
    const reporters = callersOf(document, REPORTER).map(([id]) => id);
    const jobs = jobsOf(document)
        .map(([id]) => id)
        .filter((id) => !reporters.includes(id));
    for (const [id, job] of callers) {
        const missing = jobs.filter(
            (other) =>
                !callers.some(([c]) => c === other) && !needsOf(job).has(other),
        );
        if (missing.length > 0)
            faults.push(
                `${name}: job ${id} does not wait for ${missing.join(", ")}`,
            );
        const condition = text(job["if"]);
        for (const part of [
            "always()",
            "github.event_name == 'schedule'",
            "contains(needs.*.result, 'success')",
            "!contains(needs.*.result, 'failure')",
        ])
            if (!condition.includes(part))
                faults.push(`${name}: the if of job ${id} lacks ${part}`);
        const given = job["with"];
        if (
            !isMapping(given) ||
            text(given["check"]) !== name.replace(/\.ya?ml$/, "")
        )
            faults.push(
                `${name}: job ${id} must pass check: ${name.replace(/\.ya?ml$/, "")}`,
            );
    }
    return faults;
};

/** The checks the unit of the heartbeats declares: name to schedule and grace in seconds. */
export function heartbeatTable(
    hcl: string,
): Record<string, { schedule: string; grace: number }> {
    const table: Record<string, { schedule: string; grace: number }> = {};
    for (const m of hcl.matchAll(
        /"([\w-]+)"\s*=\s*\{\s*schedule\s*=\s*"([^"]+)",\s*grace\s*=\s*(\d+)\s*\}/g,
    ))
        table[m[1] ?? ""] = { schedule: m[2] ?? "", grace: Number(m[3]) };
    return table;
}

/** A workflow that calls the heartbeat has a check declared in code with its cron. */
export function heartbeatTableFaults(
    name: string,
    content: string,
    table: Record<string, { schedule: string }>,
): string[] {
    let document: Document;
    try {
        document = load(name, content);
    } catch {
        return [];
    }
    if (callersOf(document, HEARTBEAT).length === 0) return [];
    const on = document["on"];
    const schedule = isMapping(on) ? on["schedule"] : undefined;
    const crons = (Array.isArray(schedule) ? schedule : [])
        .filter(isMapping)
        .map((entry) => text(entry["cron"]));
    const check = table[name.replace(/\.ya?ml$/, "")];
    if (check === undefined)
        return [`${name}: has no check in ${HEARTBEAT_UNIT}; declare it there`];
    if (crons.length !== 1 || crons[0] !== check.schedule)
        return [
            `${name}: its cron ${JSON.stringify(crons)} is not the schedule "${check.schedule}" of its check in ${HEARTBEAT_UNIT}`,
        ];
    return [];
}

export const HEARTBEAT_UNIT = "infrastructure/monitoring/heartbeat.tf";

export const GUARDS = {
    shell,
    agentCheckout,
    killSwitch,
    hostedRunner,
    mergeQueue,
    autoMerge,
    hardenedRunner,
    scheduledFailure,
    scheduledHeartbeat,
} as const;
export type GuardName = keyof typeof GUARDS;
export const ALLOWED_GUARD = "allowedActions";

/** The faults of one guard in one workflow, or of every guard when none is named. The list of allowed actions is read only when its patterns are given. */
export function faultsOf(
    guard: GuardName | typeof ALLOWED_GUARD | null,
    name: string,
    content: string,
    patterns?: readonly string[],
): string[] {
    let document: Document;
    try {
        document = load(name, content);
    } catch (error) {
        if (error instanceof Unreadable)
            return [`${name}: cannot be read (${error.message})`];
        throw error;
    }
    if (guard === ALLOWED_GUARD)
        return allowedActionFaults(name, document, patterns ?? []);
    const names =
        guard === null ? (Object.keys(GUARDS) as GuardName[]) : [guard];
    const faults = names.flatMap((g) => GUARDS[g](name, document));
    if (guard === null && patterns !== undefined)
        faults.push(...allowedActionFaults(name, document, patterns));
    return faults;
}

const yamlFiles = (directory: string): string[] =>
    existsSync(directory)
        ? readdirSync(directory)
              .filter((n) => n.endsWith(".yml") || n.endsWith(".yaml"))
              .toSorted()
        : [];

export function checkDirectory(
    root: string,
    guard: GuardName | typeof ALLOWED_GUARD | null = null,
): string[] {
    const base = join(root, ".github");
    const directory = join(base, "workflows");
    const listed = join(root, ALLOWED_LIST);
    const patterns = existsSync(listed)
        ? allowedPatterns(readFileSync(listed, "utf8"))
        : undefined;
    const faults: string[] = [];
    const unit = join(root, HEARTBEAT_UNIT);
    const table = existsSync(unit)
        ? heartbeatTable(readFileSync(unit, "utf8"))
        : undefined;
    for (const file of yamlFiles(directory)) {
        const content = readFileSync(join(directory, file), "utf8");
        faults.push(...faultsOf(guard, file, content, patterns));
        if (
            table !== undefined &&
            (guard === null || guard === "scheduledHeartbeat")
        )
            faults.push(...heartbeatTableFaults(file, content, table));
    }
    // A composite action runs inside the jobs that call it: its steps use actions too.
    if ((guard === null || guard === ALLOWED_GUARD) && patterns !== undefined) {
        const actions = join(base, "actions");
        for (const folder of existsSync(actions)
            ? readdirSync(actions).toSorted()
            : []) {
            const file = join(actions, folder, "action.yml");
            if (existsSync(file))
                faults.push(
                    ...faultsOf(
                        ALLOWED_GUARD,
                        `actions/${folder}`,
                        readFileSync(file, "utf8"),
                        patterns,
                    ),
                );
        }
    }
    return faults;
}

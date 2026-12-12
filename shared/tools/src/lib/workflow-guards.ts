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

/** The workflow of the required check runs for pull requests and the merge queue, and its required job runs whatever the jobs it needs did. No
 * workflow compares a run of the queue with the entry ahead: the queue merges a group on the verdict
 * of its head (HEADGREEN), so that run checks everything the default branch does not hold yet.
 */
const mergeQueue: Guard = (name, document) => {
    const scoped = JSON.stringify(document).includes("merge_group.base_sha")
        ? [
              `${name}: a run of the merge queue compares with the entry ahead (merge_group.base_sha); compare with origin/main`,
          ]
        : [];
    const job = jobsOf(document).find(([id]) => id === REQUIRED_JOB)?.[1];
    if (!isMapping(job)) return scoped;
    const faults = [
        ...scoped,
        ...["pull_request", "merge_group"]
            .filter((event) => !triggers(document).has(event))
            .map(
                (event) =>
                    `${name}: the required check does not run on ${event}`,
            ),
    ];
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

export const GUARDS = {
    shell,
    agentCheckout,
    killSwitch,
    hostedRunner,
    mergeQueue,
    autoMerge,
    hardenedRunner,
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
    for (const file of yamlFiles(directory))
        faults.push(
            ...faultsOf(
                guard,
                file,
                readFileSync(join(directory, file), "utf8"),
                patterns,
            ),
        );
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

// The budget of the GitHub API of a pull request's run (requirement aPullRequestRunStaysWithinItsApiBudget):
// every workflow of the repository draws on one hourly allowance of the job token, so the steps that ask the
// API are counted in the generated workflows, the worst case of a run (every path filter matching, every
// condition true, every static matrix at its size), and a push that cancels the run before it is read must
// cancel it. Pure functions of the texts of the workflows and of the facts CUE declares.
import { parseYamlText } from "../../../core/src/index.ts";

export interface DeclaredApiBudget {
    /** The `uses` of the actions whose steps ask the REST API with the job's token. */
    readonly actions: readonly string[];
    readonly budget: number;
}

type Mapping = Readonly<Record<string, unknown>>;

const isMapping = (value: unknown): value is Mapping =>
    typeof value === "object" && value !== null && !Array.isArray(value);

const LOCAL_WORKFLOW = /^\.\/\.github\/workflows\/([^/]+\.ya?ml)$/;
const JOB_TOKEN =
    /\$\{\{\s*(?:inputs\.([\w-]+)\s*&&\s*)?(?:github\.token|secrets\.GITHUB_TOKEN)\b/;

function mapping(value: unknown): Mapping {
    return isMapping(value) ? value : {};
}

function matrixSize(job: Mapping): number {
    const matrix = mapping(mapping(job["strategy"])["matrix"]);
    let size = 1;
    for (const [key, values] of Object.entries(matrix))
        if (key !== "include" && key !== "exclude" && Array.isArray(values))
            size *= values.length;
    return size;
}

/** Whether a value hands the job token to a step; a token behind `inputs.<name> &&` only when the caller sets that input. */
function passesJobToken(value: unknown, inputs: Mapping): boolean {
    if (typeof value === "string") {
        const found = JOB_TOKEN.exec(value);
        if (found === null) return false;
        return found[1] === undefined || inputs[found[1]] === true;
    }
    const inner = Array.isArray(value) ? value : Object.values(mapping(value));
    return inner.some((v) => passesJobToken(v, inputs));
}

/** Whether a step asks the API with the job's token: it uses a declared action, or hands the token to what it runs. */
function stepAsksTheApi(
    step: Mapping,
    actions: ReadonlySet<string>,
    inputs: Mapping,
): boolean {
    const uses = typeof step["uses"] === "string" ? step["uses"].trim() : "";
    return (
        actions.has(uses) ||
        passesJobToken(step["env"], inputs) ||
        passesJobToken(step["with"], inputs)
    );
}

function jobCost(
    job: Mapping,
    workflows: ReadonlyMap<string, Mapping>,
    actions: ReadonlySet<string>,
    seen: readonly string[],
    inputs: Mapping,
): number {
    const called = LOCAL_WORKFLOW.exec(
        typeof job["uses"] === "string" ? job["uses"] : "",
    )?.[1];
    const size = matrixSize(job);
    if (called !== undefined) {
        const callee = workflows.get(called);
        if (callee === undefined || seen.includes(called)) return 0;
        return (
            size *
            workflowCost(
                callee,
                workflows,
                actions,
                [...seen, called],
                mapping(job["with"]),
            )
        );
    }
    const steps = Array.isArray(job["steps"]) ? job["steps"] : [];
    return (
        size *
        steps.filter((s) => isMapping(s) && stepAsksTheApi(s, actions, inputs))
            .length
    );
}

function workflowCost(
    workflow: Mapping,
    workflows: ReadonlyMap<string, Mapping>,
    actions: ReadonlySet<string>,
    seen: readonly string[],
    inputs: Mapping = {},
): number {
    return Object.values(mapping(workflow["jobs"]))
        .map((job) => jobCost(mapping(job), workflows, actions, seen, inputs))
        .reduce((sum, n) => sum + n, 0);
}

const startedByPullRequest = (workflow: Mapping): boolean =>
    "pull_request" in mapping(workflow["on"]);

/** The steps that ask the API in one pull request's run of each workflow it starts. */
export function pullRequestApiSteps(
    texts: ReadonlyMap<string, string>,
    declared: DeclaredApiBudget,
): ReadonlyMap<string, number> {
    const workflows = new Map(
        [...texts].map(
            ([name, text]) =>
                [name, mapping(parseYamlText(name, text))] as const,
        ),
    );
    const actions = new Set(declared.actions);
    return new Map(
        [...workflows]
            .filter(([, w]) => startedByPullRequest(w))
            .map(
                ([name, w]) =>
                    [
                        name,
                        workflowCost(w, workflows, actions, [name]),
                    ] as const,
            )
            .filter(([, n]) => n > 0),
    );
}

export function apiBudgetFaults(
    texts: ReadonlyMap<string, string>,
    declared: DeclaredApiBudget,
): string[] {
    const faults: string[] = [];
    const steps = pullRequestApiSteps(texts, declared);
    const total = [...steps.values()].reduce((sum, n) => sum + n, 0);
    if (total > declared.budget)
        faults.push(
            `a pull request run has ${String(total)} steps that ask the GitHub API, more than the budget of ${String(declared.budget)} (${[...steps].map(([w, n]) => `${w}: ${String(n)}`).join(", ")}); cut a step or its matrix, or gate it on the files it reads, in .github/pipeline`,
        );
    for (const [name, text] of texts) {
        const workflow = mapping(parseYamlText(name, text));
        if (!startedByPullRequest(workflow)) continue;
        const cancel = mapping(workflow["concurrency"])["cancel-in-progress"];
        if (typeof cancel !== "boolean" && typeof cancel !== "string")
            faults.push(
                `${name}: a new push does not cancel the run in progress of a pull request; give it a concurrency with cancel-in-progress`,
            );
        else if (
            cancel === false ||
            (typeof cancel === "string" &&
                !cancel.includes("pull_request") &&
                cancel !== "true")
        )
            faults.push(
                `${name}: cancel-in-progress does not hold for a pull request`,
            );
    }
    return faults;
}

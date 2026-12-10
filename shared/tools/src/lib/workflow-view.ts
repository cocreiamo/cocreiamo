// A workflow as the practice checks read it: its triggers, its jobs and their steps, typed. Only what
// the checks of practice.ts judge is modelled; a job or a step that is not a mapping is left out, as
// the Python reader of the guards did.
import { FileError, parseYamlText } from "../../../core/src/index.ts";

export interface StepView {
    readonly uses: string;
    readonly run: string;
    /** The text of `if`, or "" */
    readonly condition: string;
    /** `with`, as the values the YAML holds. */
    readonly with: Readonly<Record<string, unknown>>;
    /** `env`, as the values the YAML holds. */
    readonly env: Readonly<Record<string, unknown>>;
}

export interface JobView {
    readonly id: string;
    /** A job that calls a reusable workflow (`uses`) has no runner of its own. */
    readonly callsWorkflow: boolean;
    /** `runs-on` when it is a string. */
    readonly runsOn: string | undefined;
    /** What `runs-on` is, for a message. */
    readonly runsOnText: string;
    readonly condition: string;
    readonly hasEnvironment: boolean;
    readonly steps: readonly StepView[];
    /** Every key and every string value of the job, at any depth. */
    readonly strings: readonly string[];
}

export interface WorkflowView {
    readonly triggers: ReadonlySet<string>;
    readonly jobs: readonly JobView[];
}

type Mapping = Readonly<Record<string, unknown>>;

function isMapping(value: unknown): value is Mapping {
    return typeof value === "object" && value !== null && !Array.isArray(value);
}

/** `str()` of a value that may be missing: the text of a scalar, "" when absent. */
export function textOfValue(value: unknown): string {
    if (value === undefined || value === null) return "";
    if (typeof value === "string") return value;
    if (
        typeof value === "number" ||
        typeof value === "boolean" ||
        typeof value === "bigint"
    )
        return String(value);
    return JSON.stringify(value);
}

export function stringsIn(value: unknown): string[] {
    if (typeof value === "string") return [value];
    if (Array.isArray(value))
        return value.flatMap((item: unknown) => stringsIn(item));
    if (isMapping(value))
        return Object.entries(value).flatMap(([key, item]) => [
            key,
            ...stringsIn(item),
        ]);
    return [];
}

function triggersOf(document: Mapping): Set<string> {
    const on = document["on"];
    if (isMapping(on)) return new Set(Object.keys(on));
    if (Array.isArray(on))
        return new Set(on.filter((t): t is string => typeof t === "string"));
    if (typeof on === "string")
        return new Set(
            on
                .replace(/^\[|\]$/g, "")
                .split(",")
                .map((t) => t.trim())
                .filter((t) => t !== ""),
        );
    return new Set();
}

function stepOf(step: Mapping): StepView {
    const withValue = step["with"];
    const envValue = step["env"];
    return {
        uses: textOfValue(step["uses"]),
        run: textOfValue(step["run"]),
        condition: textOfValue(step["if"]),
        with: isMapping(withValue) ? withValue : {},
        env: isMapping(envValue) ? envValue : {},
    };
}

function jobOf(id: string, job: Mapping): JobView {
    const runner = job["runs-on"];
    const steps = Array.isArray(job["steps"]) ? job["steps"] : [];
    return {
        id,
        callsWorkflow: "uses" in job,
        runsOn: typeof runner === "string" ? runner : undefined,
        runsOnText: runner === undefined ? "None" : textOfValue(runner),
        condition: textOfValue(job["if"]),
        hasEnvironment: "environment" in job,
        steps: steps.filter(isMapping).map(stepOf),
        strings: stringsIn(job),
    };
}

/** Reads the text of a workflow; fails with a FileError when it is not a mapping. */
export function readWorkflow(name: string, text: string): WorkflowView {
    const document = parseYamlText(name, text);
    if (!isMapping(document))
        throw new FileError(name, "", "workflow is not a mapping");
    const jobs = document["jobs"];
    return {
        triggers: triggersOf(document),
        jobs: isMapping(jobs)
            ? Object.entries(jobs).flatMap(([id, job]) =>
                  isMapping(job) ? [jobOf(id, job)] : [],
              )
            : [],
    };
}

// What the supply chain of the monorepo promises, read from the workflows as data: every job that
// releases an artefact is tied, through its `needs`, to a job that attests the artefact's provenance
// and its bill of materials (releasedArtefactsCarryProvenanceAndBillOfMaterials); code scanning
// analyses every language of the tracked files on a change, in the merge queue, on main and weekly
// (codeScanningRunsOnEveryChangeAndWeekly); the preview of a pull request is no release and is never
// attested (aPreviewIsNeverAttested). Each function is pure: the files come in as text.
import { parseYamlText } from "../../../core/src/index.ts";

interface Step {
    readonly uses?: string;
    readonly run?: string;
    readonly with?: Readonly<Record<string, unknown>>;
}

interface Job {
    readonly permissions?: Readonly<Record<string, string>>;
    readonly needs?: string | readonly string[];
    readonly steps?: readonly Step[];
    readonly uses?: string;
    readonly with?: Readonly<Record<string, unknown>>;
}

interface Workflow {
    readonly on?: unknown;
    readonly jobs?: Readonly<Record<string, Job>>;
}

const asWorkflow = (file: string, text: string): Workflow =>
    (parseYamlText(file, text) ?? {}) as Workflow;

const needsOf = (job: Job): readonly string[] =>
    job.needs === undefined
        ? []
        : typeof job.needs === "string"
          ? [job.needs]
          : job.needs;

const SITE_ACTION = /\/services\/sites(@[0-9a-f]{40})?$/;

/**
 * What a step publishes: an image copied by digest, a Worker deployed, a site written to its bucket.
 * The commands are read from the workflows that release today; a release through another command is
 * the reviewer's to see, and the job would then also lack `attestations: write`, which the first
 * clause of `releaseFaults` reads.
 */
export const PUBLISHING_STEPS: readonly RegExp[] = [
    /mise run \/\/:release:copy\b/,
    /mise run \/\/:worker:deploy\b/,
    SITE_ACTION,
];

/**
 * Whether a job publishes only previews: the action of the sites given a non-empty `prefix`
 * (`pr-<number>/`) publishes the preview of a pull request, which is not a release
 * (decision 2026-12-11-a-preview-is-not-a-release).
 */
function publishesOnlyPreviews(job: Job): boolean {
    const publishing = (job.steps ?? []).filter((s) =>
        PUBLISHING_STEPS.some((p) => p.test(s.run ?? s.uses ?? "")),
    );
    return (
        publishing.length > 0 &&
        publishing.every(
            (s) =>
                SITE_ACTION.test(s.uses ?? "") &&
                typeof s.with?.["prefix"] === "string" &&
                s.with["prefix"] !== "",
        )
    );
}

const PROVENANCE = /^actions\/attest-build-provenance@/;
const ATTEST = /^actions\/attest@/;
const ATTEST_SBOM = /^actions\/attest-sbom@/;

/** What a step attests: provenance, a bill of materials, or both through a local composite action. */
function attests(
    step: Step,
    localActions: ReadonlyMap<string, string>,
): { provenance: boolean; billOfMaterials: boolean } {
    const uses = step.uses ?? "";
    const local = localActions.get(uses);
    if (local !== undefined) {
        const inner =
            (asWorkflow(uses, local) as { runs?: { steps?: Step[] } }).runs
                ?.steps ?? [];
        return inner
            .map((s) => attests(s, new Map()))
            .reduce(
                (a, b) => ({
                    provenance: a.provenance || b.provenance,
                    billOfMaterials: a.billOfMaterials || b.billOfMaterials,
                }),
                { provenance: false, billOfMaterials: false },
            );
    }
    return {
        provenance: PROVENANCE.test(uses),
        billOfMaterials:
            ATTEST_SBOM.test(uses) ||
            (ATTEST.test(uses) && step.with?.["sbom-path"] !== undefined),
    };
}

/** The jobs joined to `name` through `needs`, in either direction, itself included. */
function connected(
    jobs: Readonly<Record<string, Job>>,
    name: string,
): string[] {
    const seen = new Set([name]);
    let grew = true;
    while (grew) {
        grew = false;
        for (const [other, job] of Object.entries(jobs)) {
            const linked =
                needsOf(job).some((n) => seen.has(n)) ||
                [...seen].some((s) => needsOf(jobs[s] ?? {}).includes(other));
            if (linked && !seen.has(other)) {
                seen.add(other);
                grew = true;
            }
        }
    }
    return [...seen];
}

/**
 * The faults of the release jobs of a set of workflows (file name to text). A job releases when one of
 * its steps publishes (`PUBLISHING_STEPS`) or it may write attestations; it passes when the jobs joined
 * to it attest both the provenance and the bill of materials. A caller of the reusable workflow of the
 * sites passes `attest: true`, since the attestations of that workflow are switched by it.
 */
export function releaseFaults(
    workflows: ReadonlyMap<string, string>,
    localActions: ReadonlyMap<string, string>,
    siteWorkflow = "./.github/workflows/site.yml",
): string[] {
    const faults: string[] = [];
    for (const [file, text] of workflows) {
        const jobs = asWorkflow(file, text).jobs ?? {};
        for (const [name, job] of Object.entries(jobs)) {
            if (job.uses?.startsWith(siteWorkflow) === true) {
                if (job.with?.["attest"] !== true)
                    faults.push(
                        `${file}: job ${name} calls the workflow of the sites without attest: true; the site it publishes would carry no provenance and no bill of materials`,
                    );
                continue;
            }
            if (publishesOnlyPreviews(job)) continue;
            const steps = job.steps ?? [];
            const releases =
                job.permissions?.["attestations"] === "write" ||
                steps.some((s) =>
                    PUBLISHING_STEPS.some((p) => p.test(s.run ?? s.uses ?? "")),
                );
            if (!releases) continue;
            const found = connected(jobs, name)
                .flatMap((j) => jobs[j]?.steps ?? [])
                .map((s) => attests(s, localActions));
            if (!found.some((f) => f.provenance))
                faults.push(
                    `${file}: job ${name} releases an artefact that no job of its chain attests the provenance of; add actions/attest-build-provenance to it or to a job it needs`,
                );
            if (!found.some((f) => f.billOfMaterials))
                faults.push(
                    `${file}: job ${name} releases an artefact that no job of its chain attests the bill of materials of; add an SBOM (anchore/sbom-action) and actions/attest with sbom-path`,
                );
        }
    }
    return faults;
}

/** The CodeQL language of a tracked file, or nothing for a file CodeQL does not analyse. */
export function codeqlLanguageOf(path: string): string | null {
    if (
        /^\.github\/(workflows\/[^/]+\.ya?ml|actions\/.+\/action\.ya?ml)$/.test(
            path,
        )
    )
        return "actions";
    const extension = /\.([A-Za-z0-9]+)$/.exec(path)?.[1] ?? "";
    const languages: Readonly<Record<string, string>> = {
        ts: "javascript-typescript",
        tsx: "javascript-typescript",
        mts: "javascript-typescript",
        cts: "javascript-typescript",
        js: "javascript-typescript",
        jsx: "javascript-typescript",
        mjs: "javascript-typescript",
        cjs: "javascript-typescript",
        py: "python",
        go: "go",
        java: "java-kotlin",
        kt: "java-kotlin",
        rb: "ruby",
        rs: "rust",
        cs: "csharp",
        swift: "swift",
        c: "c-cpp",
        cc: "c-cpp",
        cpp: "c-cpp",
        h: "c-cpp",
        hpp: "c-cpp",
    };
    return languages[extension] ?? null;
}

/**
 * The faults of the CodeQL workflow against the tracked files: every language they hold is in the
 * matrix, and the workflow runs on a pull request, in the merge queue, on a push to main and on a
 * schedule, with third-party code left out.
 */
export function codeScanningFaults(
    codeql: string,
    trackedFiles: readonly string[],
): string[] {
    const workflow = asWorkflow("codeql.yml", codeql);
    const faults: string[] = [];
    const on = (workflow.on ?? {}) as Record<string, unknown>;
    for (const event of ["pull_request", "merge_group", "push", "schedule"])
        if (!(event in on))
            faults.push(
                `codeql.yml: no ${event} trigger; code scanning must run on every change, in the merge queue, on main and weekly`,
            );
    const push = on["push"] as { branches?: string[] } | undefined;
    if (push !== undefined && !(push.branches ?? []).includes("main"))
        faults.push("codeql.yml: the push trigger does not name main");
    const jobs = Object.values(workflow.jobs ?? {});
    const matrix = new Set(
        jobs.flatMap(
            (j) =>
                (j as { strategy?: { matrix?: { language?: string[] } } })
                    .strategy?.matrix?.language ?? [],
        ),
    );
    const present = new Set(
        trackedFiles
            .filter((f) => !f.startsWith("third_party/"))
            .map(codeqlLanguageOf)
            .filter((l): l is string => l !== null),
    );
    for (const language of [...present].toSorted())
        if (!matrix.has(language))
            faults.push(
                `codeql.yml: the language ${language} of the tracked files is not in the matrix; add it to codeqlWorkflow in .github/pipeline/security.cue`,
            );
    if (!codeql.includes("third_party"))
        faults.push("codeql.yml: third_party is not left out of the analysis");
    return faults;
}

/**
 * The faults of the preview jobs of a set of workflows (file name to text): a job that publishes only
 * previews may not write attestations, and no job joined to it attests (aPreviewIsNeverAttested).
 */
export function previewFaults(
    workflows: ReadonlyMap<string, string>,
    localActions: ReadonlyMap<string, string>,
): string[] {
    const faults: string[] = [];
    for (const [file, text] of workflows) {
        const jobs = asWorkflow(file, text).jobs ?? {};
        for (const [name, job] of Object.entries(jobs)) {
            if (!publishesOnlyPreviews(job)) continue;
            const attested = connected(jobs, name)
                .flatMap((j) => jobs[j]?.steps ?? [])
                .map((s) => attests(s, localActions))
                .some((f) => f.provenance || f.billOfMaterials);
            if (job.permissions?.["attestations"] === "write" || attested)
                faults.push(
                    `${file}: job ${name} publishes the preview of a pull request and may attest it; a preview is built from code not yet approved and is never attested`,
                );
        }
    }
    return faults;
}

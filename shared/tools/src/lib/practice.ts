// Properties of the monorepo that were practised and checked by no one: the root files, the workflows
// and the tools of the folders (requirements of the same names in requirements/). Each check is a
// function of the text or the values it is given and returns its faults; the tests run it on the files
// of the tree and feed it a wrong input as its companion. The workflows are read as WorkflowView.
import { readdirSync, statSync } from "node:fs";
import { join, relative, sep } from "node:path";

import { FileError, parseTomlText } from "../../../core/src/index.ts";
import { readWorkflow, textOfValue } from "./workflow-view.ts";

export const SKIPPED = new Set([
    "third_party",
    "node_modules",
    ".worktrees",
    ".cache",
    ".git",
]);

export function commented(line: string): boolean {
    return line.trimStart().startsWith("#");
}

/** The files of a monorepo, the third-party forks and the caches left out, as paths relative to `root`. */
export function monorepoFiles(root: string): string[] {
    const found: string[] = [];
    const walk = (directory: string): void => {
        for (const entry of readdirSync(directory, {
            withFileTypes: true,
        }).toSorted((a, b) => a.name.localeCompare(b.name))) {
            if (SKIPPED.has(entry.name) || entry.name.startsWith("bazel-"))
                continue;
            const path = join(directory, entry.name);
            if (entry.isDirectory()) walk(path);
            else if (entry.isFile()) found.push(relative(root, path));
        }
    };
    walk(root);
    return found;
}

// ---- disabledWorkflowStartsOnlyByHand ----------------------------------------------

export function disabledFaults(name: string, text: string): string[] {
    const head = text.split("\n").slice(0, 30).join("\n");
    if (!/^#.*\bDISABLED\b/m.test(head)) return [];
    const extra = [...readWorkflow(name, text).triggers]
        .filter((t) => t !== "workflow_dispatch")
        .toSorted();
    return extra.length > 0
        ? [`${name}: disabled, and starts on ${JSON.stringify(extra)}`]
        : [];
}

// ---- everyRunnerImageIsNamedByVersion ----------------------------------------------

const VERSIONED = /^[a-z]+-\d+(\.\d+)*(-[a-z0-9]+)*$/;

export function runnerFaults(name: string, text: string): string[] {
    return readWorkflow(name, text)
        .jobs.filter(
            (job) =>
                !job.callsWorkflow &&
                (job.runsOn === undefined || !VERSIONED.test(job.runsOn)),
        )
        .map((job) => `${name}: job ${job.id} runs on ${job.runsOnText}`);
}

// ---- everyUploadedArtifactIsKeptBriefly --------------------------------------------

export function retentionFaults(
    name: string,
    text: string,
    limit: number,
): string[] {
    const faults: string[] = [];
    for (const job of readWorkflow(name, text).jobs) {
        for (const step of job.steps) {
            if (!step.uses.startsWith("actions/upload-artifact@")) continue;
            const days = textOfValue(step.with["retention-days"]);
            const kept = /^\d+$/.test(days) ? Number(days) : 0;
            if (kept <= 0 || kept > limit) {
                faults.push(
                    `${name}: job ${job.id} keeps an artifact ${days === "" || days === "0" ? "by default" : days}`,
                );
            }
        }
    }
    return faults;
}

// ---- aWorkflowThatChecksAPullRequestHoldsNoSecret ----------------------------------

const SECRET = /secrets\.(?!GITHUB_TOKEN\b)|\bsecrets:\s*inherit\b/;
const PULL_REQUEST_CANNOT_START = ["default_branch", "inputs.rollback"];

export function secretFaults(name: string, text: string): string[] {
    const faults: string[] = [];
    for (const job of readWorkflow(name, text).jobs) {
        if (PULL_REQUEST_CANNOT_START.some((g) => job.condition.includes(g)))
            continue;
        if (job.hasEnvironment || job.strings.some((s) => SECRET.test(s)))
            faults.push(
                `${name}: job ${job.id} holds a secret or an environment`,
            );
        for (const step of job.steps) {
            if (
                step.uses.startsWith("actions/checkout@") &&
                textOfValue(step.with["persist-credentials"]) !== "false"
            ) {
                faults.push(
                    `${name}: job ${job.id} leaves a credential in the checkout`,
                );
            }
        }
    }
    return faults;
}

/** The workflows that run for the merge queue, and those they call (one level, as the guard has always read). */
export function mergeGateWorkflows(
    texts: ReadonlyMap<string, string>,
): string[] {
    const found = new Set(
        [...texts]
            .filter(([name, text]) =>
                readWorkflow(name, text).triggers.has("merge_group"),
            )
            .map(([name]) => name),
    );
    for (const name of [...found].toSorted()) {
        for (const match of (texts.get(name) ?? "").matchAll(
            /uses: \.\/\.github\/workflows\/([\w.-]+\.yml)/g,
        )) {
            if (match[1] !== undefined) found.add(match[1]);
        }
    }
    return [...found].toSorted();
}

// ---- aWorkerIsDeployedOnlyAfterItsTests --------------------------------------------

export function deployFaults(name: string, text: string): string[] {
    const faults: string[] = [];
    for (const job of readWorkflow(name, text).jobs) {
        const runs = job.steps.map((s) => s.run);
        runs.forEach((run, at) => {
            if (
                /wrangler deploy|worker:deploy/.test(run) &&
                !runs.slice(0, at).some((r) => /npm test|:test\b/.test(r))
            )
                faults.push(`${name}: job ${job.id} deploys before it tests`);
        });
    }
    return faults;
}

// ---- theJobThatPublishesASiteBuildsNothing -----------------------------------------

const BUILDS = /npm (ci|run|test|install)|npx |eleventy/;

export function publishFaults(text: string): string[] {
    const job = readWorkflow("site.yml", text).jobs.find(
        (j) => j.id === "publish",
    );
    if (job === undefined) return ["no job `publish`"];
    const faults: string[] = [];
    if (!job.steps.some((s) => s.uses.startsWith("actions/download-artifact@")))
        faults.push("publishes something other than the uploaded artifact");
    for (const step of job.steps)
        if (BUILDS.test(step.run)) faults.push(`builds: ${step.run}`);
    return faults;
}

// ---- theCacheOfDownloadedToolsIsSavedOnlyFromTheDefaultBranch ----------------------

export function cacheFaults(name: string, text: string): string[] {
    const faults: string[] = [];
    for (const job of readWorkflow(name, text).jobs) {
        for (const step of job.steps) {
            if (!step.uses.startsWith("actions/cache/save@")) continue;
            if (
                !step.condition.includes("default_branch") ||
                step.condition.includes("pull_request")
            )
                faults.push(
                    `${name}: job ${job.id} saves a cache from any branch`,
                );
        }
    }
    return faults;
}

// ---- everyPathThatGovernsThePlatformHasAFounderOwner -------------------------------

export const GOVERNED: readonly string[] = [
    "/.github/",
    "/CODEOWNERS",
    "/shared/",
    "/architecture/strategy/",
    "/architecture/decisions/",
    "/architecture/portfolio/",
    "/infrastructure/",
    "/releases/routes",
    "/releases/tools/",
    "/services/build-cache/writers.json",
];
export const FOUNDER = "@cocreiamo/founder";

export function ownerFaults(
    text: string,
    governed: readonly string[],
): string[] {
    const owners = new Map<string, string[]>();
    for (const line of text.split("\n")) {
        if (line.trim() === "" || commented(line)) continue;
        const [path, ...who] = line.trim().split(/\s+/);
        if (path !== undefined) owners.set(path, who);
    }
    return governed
        .filter((p) => !(owners.get(p) ?? []).includes(FOUNDER))
        .map((p) => `${p} has no founder owner`);
}

// ---- everyInstallReadsItsLockFile --------------------------------------------------

const INSTALLS =
    /\bnpm (install|i)\b(?!.*--package-lock-only)|\bpip3? install\b|\buv (run|sync)\b(?!.*--(locked|frozen))/;

export function installFaults(name: string, text: string): string[] {
    return text
        .split("\n")
        .flatMap((line, index) =>
            !commented(line) && INSTALLS.test(line)
                ? [`${name}:${String(index + 1)}: ${line.trim()}`]
                : [],
        );
}

// ---- languageRuntimesHaveOneVersionEverywhere --------------------------------------

/** What `mise.toml` pins under `[tools]`: only the two runtimes the check compares. */
export interface MiseTools {
    readonly node: string;
    readonly python: string | undefined;
}

export function readMiseTools(file: string, text: string): MiseTools {
    const parsed = parseTomlText(file, text);
    const tools =
        typeof parsed === "object" && parsed !== null
            ? (parsed as Record<string, unknown>)["tools"]
            : undefined;
    if (typeof tools !== "object" || tools === null)
        throw new FileError(file, "tools", "is required and must be a table");
    const table = tools as Record<string, unknown>;
    const node = table["node"];
    const python = table["python"];
    if (typeof node !== "string")
        throw new FileError(file, "tools.node", "must be a string");
    if (python !== undefined && typeof python !== "string")
        throw new FileError(file, "tools.python", "must be a string");
    return { node, python };
}

export function bazelVersion(module: string, key: string): string | undefined {
    return new RegExp(`${key}_version = "([^"]+)"`).exec(module)?.[1];
}

export function runtimeVersions(
    nodeFile: string,
    mise: { readonly node: string },
    module: string,
): Record<string, string | undefined> {
    return {
        "node-version": nodeFile.trim(),
        "mise node": mise.node,
        "bazel node": bazelVersion(module, "node"),
    };
}

// ---- everyTaskScriptCarriesADescription --------------------------------------------

export function isExecutable(path: string): boolean {
    return (statSync(path).mode & 0o111) !== 0;
}

/** The executable files under a `mise-tasks` folder. */
export function taskScripts(root: string, files: readonly string[]): string[] {
    return files.filter(
        (file) =>
            file.split(sep).includes("mise-tasks") &&
            isExecutable(join(root, file)),
    );
}

export function descriptionFaults(name: string, text: string): string[] {
    const head = text.split("\n").slice(0, 5).join("\n");
    return /^# ?MISE description="[^"]{8,}"/m.test(head) ? [] : [name];
}

// ---- everyShellScriptIsLinted ------------------------------------------------------

/** The shell scripts of `mise-tasks` and `hooks` of a folder, by path in the folder. */
export function shellScripts(
    folder: string,
    files: readonly string[],
    root: string,
    firstLine: (file: string) => string,
): string[] {
    const found: string[] = [];
    for (const directory of ["mise-tasks", "hooks"]) {
        const prefix = `${folder}/${directory}/`;
        for (const file of files) {
            if (
                !file.startsWith(prefix) ||
                file.endsWith(".py") ||
                !isExecutable(join(root, file))
            )
                continue;
            if (/\b(bash|sh)\b/.test(firstLine(file)))
                found.push(file.slice(folder.length + 1));
        }
    }
    return found;
}

export function unlinted(
    scripts: readonly string[],
    miseText: string,
): string[] {
    const lint = (miseText.match(/shellcheck[^\n"']*/g) ?? []).join(" ");
    const words = new Set(lint.split(/\s+/));
    return scripts.filter((s) => !words.has(s));
}

// ---- everyScriptStartsTheInterpreterIsolated ---------------------------------------

const INTERPRETER = /(?<![\w./-])(python3?)((?:\s+-[A-Za-z]+)*)(?=\s|$)/g;
// A value of a mapping that names a language (`language: python`), which starts no interpreter.
const LANGUAGE_VALUE = /^\s*(?:-\s+)?(?!run\b)[\w-]+:\s+python3?\s*$/;

export function isolationFaults(name: string, text: string): string[] {
    const faults: string[] = [];
    text.split("\n").forEach((line, index) => {
        if (
            commented(line) ||
            (name.includes("mise.toml") && line.includes("python =")) ||
            LANGUAGE_VALUE.test(line)
        )
            return;
        for (const match of line.matchAll(INTERPRETER)) {
            if (!(match[2] ?? "").includes("I"))
                faults.push(`${name}:${String(index + 1)}: ${line.trim()}`);
        }
    });
    return faults;
}

// ---- aScriptOfABareRunnerUsesOnlyTheStandardLibrary --------------------------------

/** The scripts a workflow runs with the isolated interpreter, as paths under `shared/`. */
export function pythonRunnerScripts(text: string): string[] {
    return [
        ...text.matchAll(
            /python3? -I[ -B]*"?\$\w+\/(mise-tasks\/[\w/.-]+\.py)/g,
        ),
    ].flatMap((m) => (m[1] === undefined ? [] : [m[1]]));
}

/** The scripts a workflow runs with `node` directly, as written in the workflow. */
export function nodeRunnerScripts(text: string): string[] {
    return [
        ...text.matchAll(/\bnode\s+(?:--[\w=-]+\s+)*"?([\w$/.{}-]+\.ts)\b/g),
    ].flatMap((m) => (m[1] === undefined ? [] : [m[1]]));
}

/** The modules a TypeScript source imports that are neither `node:` built-ins nor relative files. */
export function foreignNodeImports(source: string): string[] {
    const found = new Set<string>();
    for (const match of source.matchAll(
        /^\s*(?:import|export)\s[^'"]*?from\s+["']([^"']+)["']|^\s*import\s+["']([^"']+)["']/gm,
    )) {
        const module = match[1] ?? match[2] ?? "";
        if (!module.startsWith("node:") && !module.startsWith("."))
            found.add(module);
    }
    return [...found].toSorted();
}

/** The imports that a Python script's modules beside it do not satisfy: the stdlib is a parameter. */
export function foreignPythonImports(
    imported: readonly string[],
    stdlib: ReadonlySet<string>,
    beside: (name: string) => boolean,
): string[] {
    return imported
        .filter((name) => !beside(name) && !stdlib.has(name))
        .toSorted();
}

// ---- theSecretScanUsesTheWholeDefaultRuleSet ---------------------------------------

export interface GitleaksConfig {
    readonly extend?: { readonly useDefault?: boolean };
    readonly rules?: readonly unknown[];
    readonly allowlists?: readonly {
        readonly regexes?: readonly string[];
        readonly stopwords?: readonly string[];
        readonly paths?: readonly string[];
    }[];
}

function stringList(
    file: string,
    field: string,
    value: unknown,
): string[] | undefined {
    if (value === undefined) return undefined;
    if (!Array.isArray(value) || value.some((i) => typeof i !== "string"))
        throw new FileError(file, field, "must be a list of strings");
    return value as string[];
}

export function readGitleaks(file: string, text: string): GitleaksConfig {
    const parsed = parseTomlText(file, text) as Record<string, unknown>;
    const extendValue = parsed["extend"];
    let extend: { useDefault?: boolean } | undefined;
    if (extendValue !== undefined) {
        if (typeof extendValue !== "object" || extendValue === null)
            throw new FileError(file, "extend", "must be a table");
        const useDefault = (extendValue as Record<string, unknown>)[
            "useDefault"
        ];
        if (useDefault !== undefined && typeof useDefault !== "boolean")
            throw new FileError(file, "extend.useDefault", "must be a boolean");
        extend = useDefault === undefined ? {} : { useDefault };
    }
    const rules = parsed["rules"];
    if (rules !== undefined && !Array.isArray(rules))
        throw new FileError(file, "rules", "must be an array of tables");
    const lists = parsed["allowlists"];
    if (lists !== undefined && !Array.isArray(lists))
        throw new FileError(file, "allowlists", "must be an array of tables");
    const allowlists = (lists ?? []).map((item: unknown, index: number) => {
        if (typeof item !== "object" || item === null)
            throw new FileError(
                file,
                `allowlists[${String(index)}]`,
                "must be a table",
            );
        const table = item as Record<string, unknown>;
        const where = `allowlists[${String(index)}]`;
        const regexes = stringList(file, `${where}.regexes`, table["regexes"]);
        const stopwords = stringList(
            file,
            `${where}.stopwords`,
            table["stopwords"],
        );
        const paths = stringList(file, `${where}.paths`, table["paths"]);
        return {
            ...(regexes === undefined ? {} : { regexes }),
            ...(stopwords === undefined ? {} : { stopwords }),
            ...(paths === undefined ? {} : { paths }),
        };
    });
    return {
        ...(extend === undefined ? {} : { extend }),
        ...(rules === undefined ? {} : { rules }),
        allowlists,
    };
}

export function gitleaksFaults(config: GitleaksConfig): string[] {
    const faults: string[] = [];
    if (config.extend?.useDefault !== true)
        faults.push("the default rules are not used");
    if ((config.rules ?? []).length > 0)
        faults.push("a rule of our own replaces the default set");
    for (const allowed of config.allowlists ?? []) {
        if (
            (allowed.regexes ?? []).length > 0 ||
            (allowed.stopwords ?? []).length > 0 ||
            (allowed.paths ?? []).length === 0
        )
            faults.push(
                `allowed by something other than a path: ${JSON.stringify(allowed)}`,
            );
    }
    return faults;
}

// ---- aSecretFindingNeverPrintsItsValue ---------------------------------------------

export function unredacted(scriptText: string): string[] {
    return scriptText
        .split("\n")
        .filter(
            (line) =>
                /\bgitleaks\b.*\b(git|detect|dir)\b/.test(line) &&
                !commented(line) &&
                !line.includes("--redact"),
        );
}

// ---- everyTextFileHasTheOneEncodingAndLineEnding -----------------------------------

export function encodingFaults(name: string, data: Uint8Array): string[] {
    if (data.includes(0)) return [];
    let text: string;
    try {
        text = new TextDecoder("utf-8", { fatal: true }).decode(data);
    } catch {
        return [`${name}: not UTF-8`];
    }
    const faults: string[] = [];
    if (text.includes("\r")) faults.push(`${name}: a carriage return`);
    if (text !== "" && !text.endsWith("\n"))
        faults.push(`${name}: no final newline`);
    // A licence text is kept exactly as its steward publishes it.
    const verbatim = name.endsWith(".md") || name.startsWith("LICENSES/");
    if (!verbatim && /[ \t]+$/m.test(text))
        faults.push(`${name}: trailing whitespace`);
    return faults;
}

/** The tracked files of a repository from `git ls-files -z`, the third-party forks left out. */
export function trackedFiles(
    listed: string,
    isFile: (name: string) => boolean,
): string[] {
    return listed
        .split("\0")
        .filter((n) => n !== "" && !n.startsWith("third_party/") && isFile(n));
}

// ---- everyToolIsAdoptedAtAPinnedVersion -----------------------------------------------
//
// A tool is adopted only at a version that is written exactly and, where a lock file exists for its kind,
// locked: mise tools (exact version, and a checksum in mise.lock), actions (a full commit), npm packages
// (exact, with the lock file), container images (a digest), OpenTofu providers and tflint rulesets (exact,
// with the lock), and a tool a task downloads itself (refused). The mise, npm and tool-download checks
// are here; the actions are read by this file too, and zizmor's unpinned-uses reads them again.

const EXACT = /^[vV]?(\d+\.\d+\.\d+([-+.][\w.+-]*)?|\d{8})$/;
const FUZZY = /[\^~<>*|]|^=|\bx\b|\.x\b|^(latest|stable|lts)$/i;

/** A version written exactly: three numeric parts at least, no range, no wildcard, no moving name. */
export function isExactVersion(version: string): boolean {
    const bare = version.replace(/^[A-Za-z][\w-]*-(?=\d)/, "");
    return EXACT.test(bare) && !FUZZY.test(bare);
}

function versionOf(value: unknown): string | undefined {
    if (typeof value === "string") return value;
    if (Array.isArray(value)) return value.map(String).join(" ");
    if (typeof value === "object" && value !== null) {
        const version = (value as Record<string, unknown>)["version"];
        return typeof version === "string" ? version : "";
    }
    return "";
}

/** The `[tools]` tables of a mise.toml, those of the file and those of its tasks, as name to version. */
function miseToolTables(file: string, text: string): Map<string, string> {
    const parsed = parseTomlText(file, text) as Record<string, unknown>;
    const found = new Map<string, string>();
    const take = (table: unknown): void => {
        if (typeof table !== "object" || table === null) return;
        for (const [name, value] of Object.entries(table))
            found.set(name, versionOf(value) ?? "");
    };
    take(parsed["tools"]);
    const tasks = parsed["tasks"];
    if (typeof tasks === "object" && tasks !== null)
        for (const task of Object.values(tasks))
            if (typeof task === "object" && task !== null)
                take((task as Record<string, unknown>)["tools"]);
    return found;
}

/** The faults of a mise.toml and its lock: a tool without an exact version, or without a checksum in the lock. */
export function miseToolFaults(
    file: string,
    text: string,
    lock: string | undefined,
): string[] {
    const tools = miseToolTables(file, text);
    const faults: string[] = [];
    let locked: Record<string, unknown> = {};
    if (tools.size > 0) {
        if (lock === undefined)
            faults.push(`${file}: tools without a mise.lock beside it`);
        else {
            const parsed = parseTomlText(`${file}.lock`, lock) as Record<
                string,
                unknown
            >;
            const table = parsed["tools"];
            locked =
                typeof table === "object" && table !== null
                    ? (table as Record<string, unknown>)
                    : {};
        }
    }
    for (const [name, version] of tools) {
        if (!isExactVersion(version))
            faults.push(
                `${file}: ${name} is "${version}", not an exact version`,
            );
        if (
            lock !== undefined &&
            !/"(checksum|digest)"/.test(JSON.stringify(locked[name] ?? ""))
        )
            faults.push(`${file}: ${name} has no checksum in mise.lock`);
    }
    return faults;
}

/** A dependency of a package.json whose version is not exact, as "name@spec"; the lock file beside the workspace root fixes what a range resolves to, and the gaps list says which ranges are still allowed. */
export function npmRanges(file: string, text: string): string[] {
    const manifest = JSON.parse(text) as Record<string, unknown>;
    const ranges: string[] = [];
    for (const section of [
        "dependencies",
        "devDependencies",
        "optionalDependencies",
        "peerDependencies",
    ]) {
        const table = manifest[section];
        if (typeof table !== "object" || table === null) continue;
        for (const [name, spec] of Object.entries(table))
            if (typeof spec !== "string" || !isExactVersion(spec))
                ranges.push(`${file}:${name}`);
    }
    return ranges;
}

/** The ranges not in the list of gaps, and the gaps that are no range any more (the list only shrinks). */
export function gapFaults(
    ranges: readonly string[],
    gaps: readonly string[],
): string[] {
    return [
        ...ranges
            .filter((r) => !gaps.includes(r))
            .map((r) => `${r} is not an exact version`),
        ...gaps
            .filter((g) => !ranges.includes(g))
            .map(
                (g) =>
                    `${g} is in the list of gaps and is exact now: remove it`,
            ),
    ];
}

const FROM = /^\s*FROM\s+(?!scratch\b)(\S+)/i;

/** A container image named by a tag, or not at all, instead of by digest. */
export function imageFaults(name: string, text: string): string[] {
    return text.split("\n").flatMap((line, index) => {
        if (commented(line)) return [];
        const from = FROM.exec(line)?.[1];
        const bad =
            (from !== undefined &&
                !from.includes("@sha256:") &&
                !/^\$\{?\w+\}?$/.test(from)) ||
            (/(docker\.io|ghcr\.io|quay\.io|gcr\.io|mcr\.microsoft\.com|public\.ecr\.aws|registry\.[\w.-]+)\/[\w./-]+:[\w.-]+/.test(
                line,
            ) &&
                !line.includes("@sha256:"));
        return bad ? [`${name}:${String(index + 1)}: ${line.trim()}`] : [];
    });
}

/** An OpenTofu provider, module or tflint ruleset at a version that is not exact. */
export function tofuVersionFaults(name: string, text: string): string[] {
    return text.split("\n").flatMap((line, index) => {
        const match = /^\s*(?:required_version|version)\s*=\s*"([^"]*)"/.exec(
            line,
        );
        return match !== null &&
            !commented(line) &&
            !isExactVersion(match[1] ?? "")
            ? [`${name}:${String(index + 1)}: ${line.trim()}`]
            : [];
    });
}

/** A directory with a versions.tf and no .terraform.lock.hcl beside it. */
export function tofuLockFaults(files: readonly string[]): string[] {
    const locks = new Set(
        files.filter((f) => f.endsWith(".terraform.lock.hcl")),
    );
    return files
        .filter((f) => f.endsWith("/versions.tf") && !f.includes("/modules/"))
        .filter(
            (f) =>
                !locks.has(f.replace(/versions\.tf$/, ".terraform.lock.hcl")),
        )
        .map((f) => `${f}: no .terraform.lock.hcl beside it`);
}

const RUNNERS = /\b(npx|bunx|pnpx|uvx|pipx run|pnpm dlx|npm exec)\b(.*)/;

/** A tool a task downloads itself: a program fetched and run (npx, uvx, pipx run, pnpm dlx) with no version and no `--no-install`, or a download piped to a shell or saved as a file. */
export function downloadFaults(name: string, text: string): string[] {
    return text.split("\n").flatMap((line, index) => {
        if (commented(line)) return [];
        const runner = RUNNERS.exec(line);
        let bad = false;
        if (runner !== null) {
            const rest = runner[2] ?? "";
            const package_ = rest
                .split(/\s+/)
                .find((w) => w !== "" && !w.startsWith("-"));
            bad =
                !/(^|\s)(--no-install|--no)(\s|$)/.test(rest) &&
                !(package_ !== undefined && /@\d+\.\d+\.\d+/.test(package_)) &&
                !(runner[1] === "npm exec" && /(^|\s)--no(\s|$)/.test(rest));
        }
        if (/\b(curl|wget)\b.*\|\s*(sudo\s+)?(sh|bash|tar|unzip)\b/.test(line))
            bad = true;
        if (
            /\b(curl|wget)\b.*(\s-[a-zA-Z]*[oO]\b|--output\b|--remote-name\b|--output-document\b)/.test(
                line,
            )
        )
            bad = true;
        return bad ? [`${name}:${String(index + 1)}: ${line.trim()}`] : [];
    });
}

/** A step that uses an action or a reusable workflow by anything but a full commit; a local path and a digest-named image are fine. */
export function unpinnedActionFaults(name: string, text: string): string[] {
    return text.split("\n").flatMap((line, index) => {
        const uses = /^\s*(?:-\s+)?uses:\s*["']?([^"'\s#]+)/.exec(line)?.[1];
        if (uses === undefined || commented(line) || uses.startsWith("./"))
            return [];
        if (uses.startsWith("docker://"))
            return uses.includes("@sha256:")
                ? []
                : [`${name}:${String(index + 1)}: ${uses}`];
        return /@[0-9a-f]{40}$/.test(uses)
            ? []
            : [`${name}:${String(index + 1)}: ${uses}`];
    });
}

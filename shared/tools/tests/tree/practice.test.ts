// Properties of the monorepo that were practised and checked by no one: the root files, the workflows and
// the tools of the folders (requirements of the same names in requirements/). Each check is a function of
// its inputs and is run on the files of this monorepo; its companion hands it a deliberately wrong input.
// The workflows are read as typed views (src/lib/workflow-view.ts).
import {
    existsSync,
    mkdtempSync,
    readdirSync,
    readFileSync,
    rmSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

import { afterAll, describe, expect, test } from "vitest";

import { capture, facts, taskFilesOf } from "../../../core/src/index.ts";
import { readWorkflow } from "../../src/lib/workflow-view.ts";
import {
    FOUNDER,
    GOVERNED,
    cacheFaults,
    deployFaults,
    descriptionFaults,
    downloadFaults,
    imageFaults,
    isExactVersion,
    miseToolFaults,
    npmRanges,
    tofuLockFaults,
    tofuVersionFaults,
    unpinnedActionFaults,
    disabledFaults,
    encodingFaults,
    foreignNodeImports,
    foreignPythonImports,
    gitleaksFaults,
    installFaults,
    isolationFaults,
    mergeGateWorkflows,
    monorepoFiles,
    nodeRunnerScripts,
    ownerFaults,
    publishFaults,
    pythonRunnerScripts,
    readGitleaks,
    readMiseTools,
    retentionFaults,
    runnerFaults,
    runtimeVersions,
    secretFaults,
    shellScripts,
    taskScripts,
    trackedFiles,
    unlinted,
    unredacted,
} from "../../src/lib/practice.ts";
import { countOf, readThreshold } from "../../src/lib/thresholds.ts";
import { pair } from "../helpers/pair.ts";
import { pythonImports, pythonStdlib } from "../helpers/python.ts";

const ROOT = resolve(import.meta.dirname, "../../..");
const MONOREPO = resolve(ROOT, "..");
const WORKFLOWS = join(MONOREPO, ".github", "workflows");

const scratch = mkdtempSync(join(tmpdir(), "shared-practice-"));
afterAll(() => {
    rmSync(scratch, { recursive: true, force: true });
});

function read(path: string): string {
    return readFileSync(path, "utf8");
}

function workflowTexts(): Map<string, string> {
    return new Map(
        readdirSync(WORKFLOWS)
            .filter((name) => name.endsWith(".yml"))
            .toSorted()
            .map((name) => [name, read(join(WORKFLOWS, name))]),
    );
}

const FILES = monorepoFiles(MONOREPO);

function folderFiles(name: string): string[] {
    return FILES.filter((file) => file === name || file.endsWith(`/${name}`));
}

function faultsOf(
    texts: ReadonlyMap<string, string>,
    check: (name: string, text: string) => string[],
): string[] {
    return [...texts].flatMap(([name, text]) => check(name, text));
}

// ---- disabledWorkflowStartsOnlyByHand ----------------------------------------------

describe("disabledWorkflowStartsOnlyByHand", () => {
    test("test_disabled_workflow_starts_only_by_hand", () => {
        const texts = workflowTexts();
        expect(faultsOf(texts, disabledFaults)).toEqual([]);
        expect([...texts.values()].some((t) => t.includes("DISABLED"))).toBe(
            true,
        );
    });

    test("test_disabled_workflow_starts_only_by_hand_detects_violation", () => {
        const manual =
            "# DISABLED until the round.\non:\n  workflow_dispatch:\n";
        expect(disabledFaults("a.yml", manual)).toEqual([]);
        expect(disabledFaults("a.yml", `${manual}  push:\n`)).not.toEqual([]);
        expect(disabledFaults("a.yml", "# Active.\non:\n  push:\n")).toEqual(
            [],
        );
    });
});

// ---- everyRunnerImageIsNamedByVersion ----------------------------------------------

function runnerText(runner: string): string {
    return `jobs:\n  a:\n    runs-on: ${runner}\n`;
}

describe("everyRunnerImageIsNamedByVersion", () => {
    test("test_every_runner_image_is_named_by_version", () => {
        const texts = workflowTexts();
        expect(texts.size).toBeGreaterThan(0);
        expect(faultsOf(texts, runnerFaults)).toEqual([]);
    });

    test("test_every_runner_image_is_named_by_version_detects_violation", () => {
        expect(runnerFaults("a.yml", runnerText("ubuntu-24.04"))).toEqual([]);
        expect(runnerFaults("a.yml", runnerText("ubuntu-latest"))).not.toEqual(
            [],
        );
        expect(
            runnerFaults("a.yml", runnerText("${{ inputs.runner }}")),
        ).not.toEqual([]);
        expect(
            runnerFaults("a.yml", "jobs:\n  a:\n    steps: []\n"),
        ).not.toEqual([]);
    });
});

// ---- everyUploadedArtifactIsKeptBriefly --------------------------------------------

function uploadText(days: number | null): string {
    const extra =
        days === null ? "" : `          retention-days: ${String(days)}\n`;
    return `jobs:\n  a:\n    steps:\n      - uses: actions/upload-artifact@abc # v1\n        with:\n          name: plan\n${extra}`;
}

describe("everyUploadedArtifactIsKeptBriefly", () => {
    test("test_every_uploaded_artifact_is_kept_briefly", () => {
        const threshold = readThreshold(
            join(ROOT, "requirements"),
            "everyUploadedArtifactIsKeptBriefly",
            "maxRetentionDays",
        );
        const days = countOf(threshold, "maxRetentionDays");
        const texts = workflowTexts();
        expect(faultsOf(texts, (n, t) => retentionFaults(n, t, days))).toEqual(
            [],
        );
        expect(
            [...texts.values()].some((t) => t.includes("upload-artifact")),
        ).toBe(true);
    });

    test("test_every_uploaded_artifact_is_kept_briefly_detects_violation", () => {
        expect(retentionFaults("a.yml", uploadText(7), 7)).toEqual([]);
        expect(retentionFaults("a.yml", uploadText(8), 7)).not.toEqual([]);
        expect(retentionFaults("a.yml", uploadText(0), 7)).not.toEqual([]);
        // The default is ninety days.
        expect(retentionFaults("a.yml", uploadText(null), 7)).not.toEqual([]);
    });
});

// ---- aWorkflowThatChecksAPullRequestHoldsNoSecret ----------------------------------

function stepText(body: string): string {
    return `jobs:\n  a:\n    runs-on: x\n    steps:\n      - ${body}\n`;
}

describe("aWorkflowThatChecksAPullRequestHoldsNoSecret", () => {
    test("test_a_workflow_that_checks_a_pull_request_holds_no_secret", () => {
        const texts = workflowTexts();
        const names = mergeGateWorkflows(texts);
        expect(names).toEqual(expect.arrayContaining(["ci.yml", "check.yml"]));
        const faults = names.flatMap((n) =>
            secretFaults(n, texts.get(n) ?? ""),
        );
        expect(faults).toEqual([]);
    });

    test("test_a_workflow_that_checks_a_pull_request_holds_no_secret_detects_violation", () => {
        expect(
            secretFaults("a.yml", stepText("uses: actions/checkout@abc")),
        ).toEqual([]);
        expect(
            secretFaults(
                "a.yml",
                stepText(
                    "run: echo\n        env:\n          K: ${{ secrets.KEY }}",
                ),
            ),
        ).not.toEqual([]);
        expect(
            secretFaults(
                "a.yml",
                stepText(
                    "run: echo\n        env:\n          K: ${{ secrets.GITHUB_TOKEN }}",
                ),
            ),
        ).toEqual([]);
        expect(
            secretFaults("a.yml", "jobs:\n  a:\n    environment: deploy\n"),
        ).not.toEqual([]);
        const guarded =
            "jobs:\n  a:\n    if: github.ref == default_branch\n    environment: deploy\n";
        expect(secretFaults("a.yml", guarded)).toEqual([]);
    });

    const withCondition = (condition: string): string =>
        `jobs:\n  plan:\n    if: ${JSON.stringify(condition)}\n    environment: plan\n`;

    test("test_a_workflow_that_checks_a_pull_request_holds_no_secret_not_from_a_fork", () => {
        expect(facts.notFromAFork).toBe(
            "github.event.pull_request.head.repo.full_name == github.repository || github.event_name == 'merge_group'",
        );
        expect(
            secretFaults("a.yml", withCondition(facts.notFromAFork)),
        ).toEqual([]);
        expect(
            readWorkflow(
                "plan.yml",
                workflowTexts().get("plan.yml") ?? "",
            ).jobs.find((j) => j.id === "plan")?.condition,
        ).toBe(facts.notFromAFork);
    });

    test("test_a_workflow_that_checks_a_pull_request_holds_no_secret_not_from_a_fork_detects_violation", () => {
        // An environment with no condition, and conditions a fork can satisfy.
        for (const text of [
            "jobs:\n  plan:\n    environment: plan\n",
            withCondition("github.event_name == 'pull_request'"),
            withCondition(
                "github.event.pull_request.head.repo.full_name != github.repository || github.event_name == 'merge_group'",
            ),
            withCondition(
                "github.event.pull_request.head.repo.full_name == github.repository || github.event_name == 'merge_group' || always()",
            ),
            withCondition(
                "github.event.pull_request.head.repo.full_name == github.repository || github.event_name == 'pull_request'",
            ),
            withCondition("github.event_name == 'merge_group' || true"),
        ])
            expect(secretFaults("a.yml", text), text).toEqual([
                "a.yml: job plan holds a secret or an environment",
            ]);
    });
});

// ---- aWorkerIsDeployedOnlyAfterItsTests --------------------------------------------

function runsText(...runs: string[]): string {
    return `jobs:\n  deploy:\n    steps:\n${runs.map((r) => `      - run: ${r}\n`).join("")}`;
}

describe("aWorkerIsDeployedOnlyAfterItsTests", () => {
    test("test_a_worker_is_deployed_only_after_its_tests", () => {
        const texts = workflowTexts();
        expect(
            [...texts.values()].some((t) =>
                /wrangler deploy|worker:deploy/.test(t),
            ),
        ).toBe(true);
        expect(faultsOf(texts, deployFaults)).toEqual([]);
    });

    test("test_a_worker_is_deployed_only_after_its_tests_detects_violation", () => {
        expect(
            deployFaults("a.yml", runsText("npm test", "npx wrangler deploy")),
        ).toEqual([]);
        expect(
            deployFaults("a.yml", runsText("npx wrangler deploy", "npm test")),
        ).not.toEqual([]);
        expect(
            deployFaults("a.yml", runsText("npx wrangler deploy")),
        ).not.toEqual([]);
    });
});

// ---- theJobThatPublishesASiteBuildsNothing -----------------------------------------

describe("theJobThatPublishesASiteBuildsNothing", () => {
    test("test_the_job_that_publishes_a_site_builds_nothing", () => {
        expect(publishFaults(read(join(WORKFLOWS, "site.yml")))).toEqual([]);
    });

    test("test_the_job_that_publishes_a_site_builds_nothing_detects_violation", () => {
        const good =
            "jobs:\n  publish:\n    steps:\n      - uses: actions/download-artifact@abc\n      - uses: ./publish\n";
        expect(publishFaults(good)).toEqual([]);
        expect(
            publishFaults(`${good}      - run: npm run build\n`),
        ).not.toEqual([]);
        expect(
            publishFaults(good.replace("download-artifact", "checkout")),
        ).not.toEqual([]);
        expect(publishFaults("jobs:\n  site:\n    steps: []\n")).not.toEqual(
            [],
        );
    });
});

// ---- theCacheOfDownloadedToolsIsSavedOnlyFromTheDefaultBranch ----------------------

function cacheText(condition: string | null): string {
    const guard = condition === null ? "" : `        if: ${condition}\n`;
    return `jobs:\n  a:\n    steps:\n      - uses: actions/cache/save@abc\n${guard}`;
}

describe("theCacheOfDownloadedToolsIsSavedOnlyFromTheDefaultBranch", () => {
    test("test_the_cache_of_downloaded_tools_is_saved_only_from_the_default_branch", () => {
        const texts = workflowTexts();
        expect(
            [...texts.values()].some((t) => t.includes("actions/cache/save")),
        ).toBe(true);
        expect(faultsOf(texts, cacheFaults)).toEqual([]);
    });

    test("test_the_cache_of_downloaded_tools_is_saved_only_from_the_default_branch_detects_violation", () => {
        const ok =
            "github.ref == format('refs/heads/{0}', github.event.repository.default_branch)";
        expect(cacheFaults("a.yml", cacheText(ok))).toEqual([]);
        expect(cacheFaults("a.yml", cacheText(null))).not.toEqual([]);
        expect(cacheFaults("a.yml", cacheText("success()"))).not.toEqual([]);
    });
});

// ---- everyPathThatGovernsThePlatformHasAFounderOwner -------------------------------

describe("everyPathThatGovernsThePlatformHasAFounderOwner", () => {
    test("test_every_path_that_governs_the_platform_has_a_founder_owner", () => {
        expect(
            ownerFaults(read(join(MONOREPO, "CODEOWNERS")), GOVERNED),
        ).toEqual([]);
        for (const path of GOVERNED)
            expect(
                existsSync(join(MONOREPO, path.replace(/^\//, ""))),
                path,
            ).toBe(true);
    });

    test("test_every_path_that_governs_the_platform_has_a_founder_owner_detects_violation", () => {
        expect(ownerFaults(`/a/ ${FOUNDER}\n`, ["/a/"])).toEqual([]);
        expect(ownerFaults("/a/ @someone\n", ["/a/"])).not.toEqual([]);
        expect(ownerFaults(`# /a/ ${FOUNDER}\n`, ["/a/"])).not.toEqual([]);
        expect(ownerFaults("", ["/a/"])).not.toEqual([]);
    });
});

// ---- everyInstallReadsItsLockFile --------------------------------------------------

function installSources(): string[] {
    return [
        ...[...workflowTexts().keys()].map((name) => join(WORKFLOWS, name)),
        ...folderFiles("mise.toml").map((file) => join(MONOREPO, file)),
    ];
}

function basename(path: string): string {
    return path.slice(path.lastIndexOf("/") + 1);
}

describe("everyInstallReadsItsLockFile", () => {
    test("test_every_install_reads_its_lock_file", () => {
        const sources = installSources();
        const faults = sources.flatMap((p) =>
            installFaults(basename(p), read(p)),
        );
        expect(faults).toEqual([]);
        expect(sources.length).toBeGreaterThan(10);
    });

    test("test_every_install_reads_its_lock_file_detects_violation", () => {
        expect(
            installFaults("a", "run: npm ci\nrun: uv run --locked pytest\n"),
        ).toEqual([]);
        expect(installFaults("a", 'run = "npm install"')).not.toEqual([]);
        expect(installFaults("a", 'run = "uv run pytest"')).not.toEqual([]);
        expect(installFaults("a", "run: pip install x")).not.toEqual([]);
        expect(
            installFaults("a", 'run = "npm install --package-lock-only"'),
        ).toEqual([]);
        expect(installFaults("a", "# npm install")).toEqual([]);
    });
});

// ---- theBuildNeverChangesTheModuleLockFile -----------------------------------------

pair(
    "test_the_build_never_changes_the_module_lock_file",
    () => {
        const options = read(join(MONOREPO, ".bazelrc")).split("\n");
        expect(options).toContain("common --lockfile_mode=error");
    },
    () => {
        expect("common --lockfile_mode=update".split("\n")).not.toContain(
            "common --lockfile_mode=error",
        );
    },
);

// ---- languageRuntimesHaveOneVersionEverywhere --------------------------------------

function distinct(versions: Record<string, string | undefined>): number {
    return new Set(Object.values(versions)).size;
}

describe("languageRuntimesHaveOneVersionEverywhere", () => {
    test("test_language_runtimes_have_one_version_everywhere", () => {
        const file = join(MONOREPO, "mise.toml");
        const mise = readMiseTools(file, read(file));
        const module = read(join(MONOREPO, "MODULE.bazel"));
        const versions = runtimeVersions(
            read(join(MONOREPO, ".node-version")),
            mise,
            module,
        );
        expect(distinct(versions), JSON.stringify(versions)).toBe(1);
    });

    test("test_language_runtimes_have_one_version_everywhere_detects_violation", () => {
        const mise = { node: "26.0.0" };
        const module = 'node_version = "26.0.0",';
        expect(distinct(runtimeVersions("26.0.0\n", mise, module))).toBe(1);
        expect(distinct(runtimeVersions("26.0.1\n", mise, module))).toBe(2);
        expect(
            distinct(
                runtimeVersions("26.0.0", mise, 'node_version = "25.0.0"'),
            ),
        ).toBe(2);
    });
});

// ---- everyTaskScriptCarriesADescription --------------------------------------------

describe("everyTaskScriptCarriesADescription", () => {
    test("test_every_task_script_carries_a_description", () => {
        // The walk of the tree is itself checked: the typed commands replace the task scripts folder by
        // folder, so the number of scripts falls to none while the files of the monorepo do not.
        expect(FILES.length).toBeGreaterThan(100);
        const scripts = taskScripts(MONOREPO, FILES);
        const faults = scripts.flatMap((p) =>
            descriptionFaults(p, read(join(MONOREPO, p))),
        );
        expect(faults).toEqual([]);
    });

    test("test_every_task_script_carries_a_description_detects_violation", () => {
        expect(
            descriptionFaults(
                "a",
                '#!/bin/sh\n#MISE description="Check the things"\n',
            ),
        ).toEqual([]);
        expect(descriptionFaults("a", "#!/bin/sh\necho\n")).not.toEqual([]);
        expect(
            descriptionFaults("a", '#!/bin/sh\n#MISE description=""\n'),
        ).not.toEqual([]);
    });
});

// ---- everyShellScriptIsLinted ------------------------------------------------------

function firstLineOf(file: string): string {
    return read(join(MONOREPO, file)).split("\n")[0] ?? "";
}

describe("everyShellScriptIsLinted", () => {
    test("test_every_shell_script_is_linted", () => {
        // A folder with no shell script left has nothing to lint: the scripts are being replaced by typed commands.
        for (const folder of ["shared", "infrastructure"]) {
            const scripts = shellScripts(folder, FILES, MONOREPO, firstLineOf);
            const mise = join(MONOREPO, folder, "mise.toml");
            const tasks = Object.values(
                taskFilesOf(join(MONOREPO, folder, "mise-tasks")),
            );
            expect(
                unlinted(
                    scripts,
                    [existsSync(mise) ? read(mise) : "", ...tasks].join("\n"),
                ),
                folder,
            ).toEqual([]);
        }
    });

    test("test_every_shell_script_is_linted_detects_violation", () => {
        const mise = 'run = "shellcheck a/x b/y"';
        expect(unlinted(["a/x", "b/y"], mise)).toEqual([]);
        expect(unlinted(["a/x", "c/z"], mise)).toEqual(["c/z"]);
        expect(unlinted(["a/x"], 'run = "echo a/x"')).toEqual(["a/x"]);
    });
});

// ---- everyScriptStartsTheInterpreterIsolated ---------------------------------------

describe("everyScriptStartsTheInterpreterIsolated", () => {
    test("test_every_script_starts_the_interpreter_isolated", () => {
        const faults = installSources().flatMap((p) =>
            isolationFaults(basename(p), read(p)),
        );
        expect(faults).toEqual([]);
    });

    test("test_every_script_starts_the_interpreter_isolated_detects_violation", () => {
        expect(isolationFaults("a.yml", "run: python3 -I -B x.py")).toEqual([]);
        expect(isolationFaults("a.yml", "run: python3 -B -I x.py")).toEqual([]);
        expect(isolationFaults("a.yml", "run: python3 x.py")).not.toEqual([]);
        expect(isolationFaults("a.yml", "run: python3 -B x.py")).not.toEqual(
            [],
        );
        expect(
            isolationFaults("a.yml", 'run: x="$(python3 -c "print(1)")"'),
        ).not.toEqual([]);
        expect(isolationFaults("a.yml", "# python3 x.py")).toEqual([]);
        expect(isolationFaults("a.yml", "          language: python")).toEqual(
            [],
        );
        expect(isolationFaults("a.yml", "      - run: python")).not.toEqual([]);
        expect(
            isolationFaults("a.yml", "          language: python x.py"),
        ).not.toEqual([]);
    });
});

// ---- aScriptOfABareRunnerUsesOnlyTheStandardLibrary --------------------------------

/** The scripts a workflow runs, by workflow: with the isolated interpreter (under mise-tasks/) or with node. */
function runnerScripts(
    find: (text: string) => string[],
): Map<string, Set<string>> {
    const found = new Map<string, Set<string>>();
    for (const [name, text] of workflowTexts()) {
        const scripts = find(text);
        if (scripts.length > 0) found.set(name, new Set(scripts));
    }
    return found;
}

function localModule(name: string): string | undefined {
    return FILES.map((f) => join(MONOREPO, f)).find(
        (f) =>
            f.startsWith(join(ROOT, "mise-tasks")) && f.endsWith(`/${name}.py`),
    );
}

/** The imports of a Python script and of the modules beside it that are not of the standard library. */
function foreignOfPython(
    path: string,
    stdlib: ReadonlySet<string>,
    seen = new Set<string>(),
): string[] {
    seen.add(path);
    const found = new Set<string>();
    const imported = pythonImports(read(path), ROOT);
    for (const name of foreignPythonImports(
        imported,
        stdlib,
        (n) => localModule(n) !== undefined,
    ))
        found.add(name);
    for (const name of imported) {
        const local = localModule(name);
        if (local !== undefined && !seen.has(local))
            for (const inner of foreignOfPython(local, stdlib, seen))
                found.add(inner);
    }
    return [...found].toSorted();
}

describe("aScriptOfABareRunnerUsesOnlyTheStandardLibrary", () => {
    test("test_a_script_of_a_bare_runner_uses_only_the_standard_library", () => {
        // Python: the scripts that workflows still start with the isolated interpreter. None left is the aim.
        const stdlib = pythonStdlib(ROOT);
        for (const [name, paths] of runnerScripts(pythonRunnerScripts)) {
            for (const path of paths) {
                const file = join(ROOT, path);
                expect(existsSync(file), file).toBe(true);
                expect(
                    foreignOfPython(file, stdlib),
                    `${name} ${file}`,
                ).toEqual([]);
            }
        }
        // TypeScript: a command a workflow starts with `node` directly runs before any install, so it
        // imports only `node:` built-ins and files beside it.
        for (const [name, paths] of runnerScripts(nodeRunnerScripts)) {
            for (const path of paths) {
                const file = join(MONOREPO, path);
                if (!existsSync(file)) continue;
                expect(
                    foreignNodeImports(read(file)),
                    `${name} ${path}`,
                ).toEqual([]);
            }
        }
    });

    test("test_a_script_of_a_bare_runner_uses_only_the_standard_library_detects_violation", () => {
        expect(
            pythonImports(
                "import os\nfrom a.b import c\nfrom . import d\n",
                scratch,
            ),
        ).toEqual(["a", "os"]);
        const stdlib = pythonStdlib(scratch);
        expect(
            foreignPythonImports(
                pythonImports("import json\n", scratch),
                stdlib,
                noneBeside,
            ),
        ).toEqual([]);
        expect(
            foreignPythonImports(
                pythonImports("import json\nimport yaml\n", scratch),
                stdlib,
                noneBeside,
            ),
        ).toEqual(["yaml"]);
        expect(
            foreignPythonImports(["yaml"], stdlib, (n) => n === "yaml"),
        ).toEqual([]);
        expect(
            pythonRunnerScripts(
                'python3 -I -B "$TOOL_PATH/mise-tasks/due/due_scan.py"',
            ),
        ).toEqual(["mise-tasks/due/due_scan.py"]);
        expect(
            foreignNodeImports(
                'import { a } from "node:fs";\nimport { b } from "./b.ts";\n',
            ),
        ).toEqual([]);
        expect(
            foreignNodeImports(
                'import { a } from "node:fs";\nimport { parse } from "yaml";\nexport * from "smol-toml";\n',
            ),
        ).toEqual(["smol-toml", "yaml"]);
        expect(
            nodeRunnerScripts("run: node shared/tools/src/bin/x.ts --check"),
        ).toEqual(["shared/tools/src/bin/x.ts"]);
    });
});

// ---- theSecretScanUsesTheWholeDefaultRuleSet ---------------------------------------

function gitleaks(text: string): string[] {
    return gitleaksFaults(readGitleaks("gitleaks.toml", text));
}

describe("theSecretScanUsesTheWholeDefaultRuleSet", () => {
    test("test_the_secret_scan_uses_the_whole_default_rule_set", () => {
        const file = join(MONOREPO, ".gitleaks.toml");
        expect(gitleaksFaults(readGitleaks(file, read(file)))).toEqual([]);
    });

    test("test_the_secret_scan_uses_the_whole_default_rule_set_detects_violation", () => {
        const base = "[extend]\nuseDefault = true\n";
        expect(gitleaks(base)).toEqual([]);
        expect(gitleaks("[extend]\nuseDefault = false\n")).not.toEqual([]);
        expect(gitleaks(`${base}[[rules]]\nid = "x"\n`)).not.toEqual([]);
        expect(
            gitleaks(`${base}[[allowlists]]\nregexes = ["x"]\n`),
        ).not.toEqual([]);
        expect(gitleaks(`${base}[[allowlists]]\npaths = ["x"]\n`)).toEqual([]);
    });
});

// ---- aSecretFindingNeverPrintsItsValue ---------------------------------------------

/** The scripts that run the scanner: the task script, or the typed command that replaced it. */
function secretScanSources(): string[] {
    return FILES.filter(
        (f) => f.startsWith("shared/tools/src/") && /secrets/.test(f),
    );
}

describe("aSecretFindingNeverPrintsItsValue", () => {
    test("test_a_secret_finding_never_prints_its_value", () => {
        const sources = secretScanSources();
        expect(sources.length).toBeGreaterThan(0);
        const text = sources.map((f) => read(join(MONOREPO, f))).join("\n");
        expect(text).toContain("gitleaks");
        expect(unredacted(text)).toEqual([]);
    });

    test("test_a_secret_finding_never_prints_its_value_detects_violation", () => {
        expect(unredacted("exec gitleaks git --no-banner --redact .")).toEqual(
            [],
        );
        expect(unredacted("exec gitleaks git --no-banner .")).not.toEqual([]);
        expect(unredacted("# gitleaks git .")).toEqual([]);
    });
});

// ---- everyTextFileHasTheOneEncodingAndLineEnding -----------------------------------

const noneBeside = (): boolean => false;

const BYTES = (text: string): Uint8Array => new TextEncoder().encode(text);

describe("everyTextFileHasTheOneEncodingAndLineEnding", () => {
    test("test_every_text_file_has_the_one_encoding_and_line_ending", () => {
        const listed = capture("git", ["ls-files", "-z"], { cwd: MONOREPO });
        const names = trackedFiles(listed, (n) =>
            existsSync(join(MONOREPO, n)),
        );
        expect(names.length).toBeGreaterThan(100);
        const faults = names.flatMap((n) =>
            encodingFaults(n, readFileSync(join(MONOREPO, n))),
        );
        expect(faults.slice(0, 20)).toEqual([]);
    });

    test("test_every_text_file_has_the_one_encoding_and_line_ending_detects_violation", () => {
        expect(encodingFaults("a.txt", BYTES("x\n"))).toEqual([]);
        expect(encodingFaults("a.txt", BYTES(""))).toEqual([]);
        expect(encodingFaults("a.txt", BYTES("x\r\n"))).not.toEqual([]);
        expect(encodingFaults("a.txt", BYTES("x"))).not.toEqual([]);
        expect(encodingFaults("a.txt", BYTES("x \n"))).not.toEqual([]);
        expect(encodingFaults("a.md", BYTES("x \n"))).toEqual([]);
        expect(
            encodingFaults("a.txt", Uint8Array.from([0xff, 0x0a])),
        ).not.toEqual([]);
        expect(encodingFaults("a.bin", Uint8Array.from([0, 0xff]))).toEqual([]);
    });
});

// ---- everyToolIsAdoptedAtAPinnedVersion ---------------------------------------------

function pinnedFaults(): string[] {
    const text = (file: string) => read(join(MONOREPO, file));
    const faults: string[] = [];
    const unlocked: string[] = [];
    for (const file of folderFiles("mise.toml")) {
        const lock = file.replace(/mise\.toml$/, "mise.lock");
        unlocked.push(
            ...miseToolFaults(
                file,
                text(file),
                FILES.includes(lock) ? text(lock) : undefined,
            ),
        );
    }
    faults.push(...unlocked);
    const yaml = FILES.filter(
        (f) =>
            /^\.github\/(workflows|actions)\/.*\.ya?ml$/.test(f) ||
            /^\.github\/pipeline\/.*\.cue$/.test(f),
    );
    for (const file of yaml.filter((f) => !f.endsWith(".cue")))
        faults.push(...unpinnedActionFaults(file, text(file)));
    const images = [
        ...yaml,
        ...folderFiles("mise.toml"),
        ...FILES.filter((f) => /(^|\/)(Docker|Container)file$/.test(f)),
    ];
    for (const file of images) faults.push(...imageFaults(file, text(file)));
    for (const file of FILES.filter((f) => /\.tf$|\.tflint\.hcl$/.test(f)))
        faults.push(...tofuVersionFaults(file, text(file)));
    faults.push(...tofuLockFaults(FILES));
    const runners = [
        ...yaml,
        ...folderFiles("mise.toml"),
        ...FILES.filter((f) => /(^|\/)mise-tasks\//.test(f)),
    ];
    for (const file of runners)
        faults.push(...downloadFaults(file, text(file)));
    const ranges = FILES.filter(
        (f) => f.endsWith("package.json") && !f.startsWith(".mise/"),
    ).flatMap((f) => npmRanges(f, text(f)));
    faults.push(...ranges.map((r) => `${r} is not an exact version`));
    return faults;
}

describe("everyToolIsAdoptedAtAPinnedVersion", () => {
    test("test_every_tool_is_adopted_at_a_pinned_version", () => {
        expect(pinnedFaults()).toEqual([]);
    });

    test("test_every_tool_is_adopted_at_a_pinned_version_detects_violation", () => {
        const lock =
            '[[tools.jq]]\nversion = "1.8.2"\n[tools.jq."platforms.linux-x64"]\nchecksum = "sha256:a"\n';
        expect(miseToolFaults("m", '[tools]\njq = "1.8.2"\n', lock)).toEqual(
            [],
        );
        for (const bad of [
            'jq = "latest"',
            'jq = "^1.8.2"',
            'jq = "1.8"',
            'jq = ">=1.8.0"',
            'jq = "1.8.x"',
        ])
            expect(miseToolFaults("m", `[tools]\n${bad}\n`, lock)).not.toEqual(
                [],
            );
        expect(
            miseToolFaults("m", '[tools]\ngh = "2.1.0"\n', lock),
        ).not.toEqual([]);
        expect(
            miseToolFaults("m", '[tools]\njq = "1.8.2"\n', undefined),
        ).not.toEqual([]);
        expect(isExactVersion("temurin-21.0.13+9.0.LTS")).toBe(true);
        expect(isExactVersion("v2.106.1")).toBe(true);

        const sha = "a".repeat(40);
        expect(
            unpinnedActionFaults(
                "w",
                `- uses: actions/checkout@${sha} # v7\n- uses: ./local\n`,
            ),
        ).toEqual([]);
        expect(
            unpinnedActionFaults("w", "- uses: actions/checkout@v7"),
        ).not.toEqual([]);
        expect(
            unpinnedActionFaults("w", "- uses: actions/checkout@main"),
        ).not.toEqual([]);

        expect(npmRanges("p", '{"dependencies":{"a":"1.2.3"}}')).toEqual([]);
        expect(npmRanges("p", '{"dependencies":{"a":"^1.2.3"}}')).toEqual([
            "p:a",
        ]);
        expect(npmRanges("p", '{"dependencies":{"a":"latest"}}')).toEqual([
            "p:a",
        ]);

        const digest = "@sha256:" + "b".repeat(64);
        expect(
            imageFaults(
                "f",
                `FROM gcr.io/x/y${digest}\nREUSE = "docker.io/fsfe/reuse:6.3.0${digest}"`,
            ),
        ).toEqual([]);
        expect(imageFaults("f", "FROM gcr.io/x/y:latest")).not.toEqual([]);
        expect(imageFaults("f", "FROM debian")).not.toEqual([]);
        expect(
            imageFaults("f", 'image = "docker.io/library/app:1"'),
        ).not.toEqual([]);

        expect(tofuVersionFaults("v.tf", 'version = "5.29.0"')).toEqual([]);
        for (const bad of [
            'version = "~> 5.0"',
            'version = ">= 5.0.0"',
            'version = "5.29"',
        ])
            expect(tofuVersionFaults("v.tf", bad)).not.toEqual([]);
        expect(
            tofuLockFaults(["a/versions.tf", "a/.terraform.lock.hcl"]),
        ).toEqual([]);
        expect(tofuLockFaults(["a/versions.tf"])).not.toEqual([]);

        expect(
            downloadFaults(
                "t",
                "run = 'npx --no-install tsc'\nnpx --yes @lhci/cli@0.16.1 autorun\ncurl -s https://x/api",
            ),
        ).toEqual([]);
        for (const bad of [
            "npx wrangler deploy",
            "npx prettier --check .",
            "uvx ruff",
            "pnpm dlx x",
            "curl -sSL https://x | sh",
            "wget https://x/t.tgz -O t.tgz",
            "curl -o tool https://x",
        ])
            expect(downloadFaults("t", bad), bad).not.toEqual([]);
    });
});

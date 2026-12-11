// The workflows as text: the install of the tools in check.yml, the moments that cancel a run, one
// version of the task runner, the secret scan, the independence of the tests and their workers. The
// analysis reads the text of the steps; each companion hands it deliberately wrong text.
import { commandRunner } from "../../../core/src/process.ts";
import {
    chmodSync,
    mkdirSync,
    mkdtempSync,
    readdirSync,
    readFileSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

import { randomInt } from "node:crypto";
import { expect } from "vitest";

import { parseTomlText } from "../../../core/src/index.ts";
import { verifies } from "../../../core/src/testing.ts";
import {
    codeScanningFaults,
    previewFaults,
    releaseFaults,
} from "../../src/lib/supply-chain.ts";
import { readThreshold } from "../../src/lib/thresholds.ts";
import { repositoryFiles } from "../../src/lib/tree-files.ts";
import { pair } from "../helpers/pair.ts";

const SHARED = resolve(import.meta.dirname, "../../..");
const MONOREPO = resolve(SHARED, "..");
const WORKFLOWS = join(MONOREPO, ".github", "workflows");
const read = (path: string): string => readFileSync(path, "utf8");
const yml = (): string[] =>
    readdirSync(WORKFLOWS)
        .filter((n) => n.endsWith(".yml"))
        .toSorted();

// ---- checkWorkflowDownloadsToolsAgain -------------------------------------------------

const SETUP_ACTION = "jdx/mise-action@";
// The workflows of the infrastructure pipeline install their tools with one attempt; they are disabled in the import
// and move to the pattern of check.yml when they are enabled again.
const PIPELINE_WORKFLOWS = [
    "apply.yml",
    "plan.yml",
    "drift.yml",
    "updates.yml",
    "promote.yml",
    "mirror.yml",
    "backup.yml",
    // These install only the one or two tools they run (`install_args`), a download too small to need the three attempts.
    "deploy-build-cache.yml",
    "deploy-sites.yml",
    "deploy-status.yml",
    "publish.yml",
    "trivy.yml",
    "zap.yml",
];
const ARCHIVES = "path: ~/.cache/mise/downloads-cas";
const KEY_PARTS = [
    "runner.os",
    "runner.arch",
    "inputs.mise-version",
    "hashFiles(format('{0}/mise.lock', inputs.folder))",
];

/** The install of the tools, which the composite action of the folder holds, written as the steps of a job so the checks read it as they read a workflow. */
function installSteps(): string {
    const action = read(
        join(MONOREPO, ".github", "actions", "install-tools", "action.yml"),
    );
    const body = (action.split("\n  steps:\n")[1] ?? "")
        .split("\n")
        .map((line) => (line === "" ? line : `  ${line}`))
        .join("\n");
    return `    steps:\n      - name: the steps before the install\n${body}`;
}

/** The steps of the single job of a workflow, each as its text. */
function stepsOf(text: string): string[] {
    const body = text.split("    steps:\n")[1] ?? "";
    return body.split(/^(?=      - )/m).slice(1);
}
const stepWith = (steps: readonly string[], marker: string): string[] =>
    steps.filter((s) => s.includes(marker));
const count = (text: string, part: string): number =>
    text.split(part).length - 1;

function toolInstallFaults(text: string): string[] {
    const steps = stepsOf(text);
    const installs = stepWith(steps, SETUP_ACTION);
    const restores = stepWith(
        stepWith(steps, "actions/cache/restore@"),
        ARCHIVES,
    );
    const saves = stepWith(stepWith(steps, "actions/cache/save@"), ARCHIVES);
    const [first, second, third] = installs;
    const [restore, save] = [restores[0], saves[0]];
    if (
        installs.length !== 3 ||
        restores.length !== 1 ||
        saves.length !== 1 ||
        !first ||
        !second ||
        !third ||
        !restore ||
        !save
    )
        return ["not three installs, one restore and one save"];
    const faults: string[] = [];
    const attempts: [number, string, string | null, boolean][] = [
        [1, first, null, true],
        [2, second, "first", true],
        [3, third, "second", false],
    ];
    for (const [number, step, previous, mayFail] of attempts) {
        if (previous === null && step.includes("\n        if:"))
            faults.push("the first attempt is conditional");
        if (
            previous !== null &&
            !step.includes(`if: steps.${previous}.outcome == 'failure'`)
        )
            faults.push(`attempt ${number} does not run only after a failure`);
        if (mayFail !== step.includes("continue-on-error: true"))
            faults.push(`attempt ${number} has the wrong allowance to fail`);
        if (!step.includes('MISE_LOCKED: "1"'))
            faults.push(`attempt ${number} is not a locked install`);
        if (!step.includes("cache: false"))
            faults.push(
                `attempt ${number} leaves the tool cache of the setup action on`,
            );
        const withPart = step.split("        with:\n")[1] ?? "";
        if (!withPart.includes("version: ${{ inputs.mise-version }}"))
            faults.push(
                `attempt ${number} does not pass the version in its with`,
            );
        if (!withPart.includes("cache: false"))
            faults.push(`attempt ${number} has no cache: false in its with`);
    }
    if (
        new Set(installs.map((s) => s.split("        uses:")[1] ?? "")).size !==
        1
    )
        faults.push("the attempts differ in their action, env or with");
    for (const [later, previous] of [
        ["second", "first"],
        ["third", "second"],
    ] as const) {
        const pause = stepWith(steps, `id: pause-${later}`);
        const p = pause[0];
        if (
            pause.length !== 1 ||
            p === undefined ||
            !p.includes("sleep 15") ||
            !p.includes(previous)
        )
            faults.push(`no pause before the ${later} attempt after a failure`);
        else if (
            steps.indexOf(p) + 1 !==
            steps.indexOf(stepWith(steps, `id: ${later}\n`)[0] ?? "")
        )
            faults.push(`the pause is not just before the ${later} attempt`);
    }
    if (!(
        steps.indexOf(restore) < steps.indexOf(first) &&
        steps.indexOf(first) < steps.indexOf(third) &&
        steps.indexOf(third) < steps.indexOf(save)
    ))
        faults.push(
            "the archives are not restored before and saved after the install",
        );
    for (const step of [restore, save])
        if (!step.includes(ARCHIVES))
            faults.push(
                "the cache holds more than the archives, or other ones",
            );
    if (restore.includes("restore-keys") || restore.includes("\n        if:"))
        faults.push(
            "the restore is conditional or falls back to another lock file",
        );
    for (const p of KEY_PARTS)
        if (!restore.includes(p)) faults.push(`the key lacks ${p}`);
    if (!save.includes("key: ${{ steps.restore.outputs.cache-primary-key }}"))
        faults.push("the save is not under the key that was restored");
    if (
        ![
            "success()",
            "cache-hit != 'true'",
            "github.event_name == 'push'",
            "github.event_name == 'workflow_dispatch'",
            "github.event.repository.default_branch",
        ].every((p) => save.includes(p))
    )
        faults.push(
            "the archives are saved by a run other than the default branch's",
        );
    return faults;
}

/** The workflows other than check.yml that use the setup action: it makes one attempt. */
const installElsewhereFaults = (
    workflows: Readonly<Record<string, string>>,
): string[] =>
    Object.entries(workflows)
        .filter(
            ([name, text]) =>
                name !== "check.yml" &&
                !PIPELINE_WORKFLOWS.includes(name) &&
                text.includes(SETUP_ACTION),
        )
        .map(([name]) => name);

const unpinnedFaults = (text: string): string[] =>
    text
        .split("\n")
        .filter(
            (line) =>
                line.includes("uses:") &&
                !line.includes("uses: ./.github/actions/") &&
                !/@[0-9a-f]{40}\b/.test(line),
        )
        .map((l) => l.trim());

verifies(
    "checkWorkflowDownloadsToolsAgain",
    () => {
        const text = read(join(WORKFLOWS, "check.yml"));
        expect(text).toContain("uses: ./.github/actions/install-tools");
        expect(toolInstallFaults(installSteps())).toEqual([]);
        expect(
            installElsewhereFaults(
                Object.fromEntries(
                    yml().map((n) => [n, read(join(WORKFLOWS, n))]),
                ),
            ),
        ).toEqual([]);
        expect(unpinnedFaults(text)).toEqual([]);
    },
    () => {
        const good = installSteps();
        expect(toolInstallFaults(good)).toEqual([]);
        const bad = (text: string, why: string): void => {
            expect(toolInstallFaults(text).length, why).toBeGreaterThan(0);
        };
        const attempt = good.indexOf("      - id: first");
        // One attempt instead of three: the second and third are removed.
        bad(
            good.slice(0, good.indexOf("      - id: pause-second")) +
                good.slice(good.indexOf("      - id: save")),
            "one attempt",
        );
        // The last attempt is allowed to fail.
        const last = good.indexOf("      - id: third");
        bad(
            good.slice(0, last) +
                good
                    .slice(last)
                    .replace(
                        "        uses:",
                        "        continue-on-error: true\n        uses:",
                    ),
            "last may fail",
        );
        // An attempt that runs although the one before did not fail.
        bad(
            good.replace(
                "if: steps.first.outcome == 'failure'\n        continue-on-error",
                "continue-on-error",
            ),
            "unconditional",
        );
        bad(good.replace("sleep 15", "true"), "no pause");
        bad(good.replace('MISE_LOCKED: "1"', "X: 1"), "unlocked");
        bad(good.replace("cache: false", "cache: true"), "tool cache on");
        const withBlock =
            "        with:\n          version: ${{ inputs.mise-version }}\n          working_directory: ${{ inputs.folder }}\n          cache: false\n";
        expect(count(good, withBlock)).toBe(3);
        bad(good.replace(withBlock, "          cache: false\n"), "no with");
        bad(
            good.replace(withBlock, "        with:\n          cache: false\n"),
            "no version",
        );
        bad(
            good.replace(
                "          path: ~/.cache/mise/downloads-cas\n          key: tool",
                "          path: ~/.cache/mise/downloads-cas\n          restore-keys: tool-\n          key: tool",
            ),
            "fallback",
        );
        bad(
            good.replaceAll(
                "github.event.repository.default_branch",
                "github.ref_name",
            ),
            "saved by any run",
        );
        bad(
            good.replace(
                "hashFiles(format('{0}/mise.lock', inputs.folder))",
                "'x'",
            ),
            "key without the lock",
        );
        // The archives restored after the install.
        const restore = good.slice(
            good.indexOf("      - id: restore"),
            attempt,
        );
        bad(
            good
                .replace(restore, "")
                .replace("      - id: save", `${restore}      - id: save`),
            "restored after",
        );
        expect(
            installElsewhereFaults({
                "other.yml": `uses: jdx/mise-action@${"a".repeat(40)}`,
            }).length,
        ).toBeGreaterThan(0);
        expect(
            unpinnedFaults("      - uses: jdx/mise-action@v5").length,
        ).toBeGreaterThan(0);
    },
);

// ---- workflowsCancelOnlySupersededCheckRuns ---------------------------------------------

const CHECK_EVENTS = ["pull_request", "merge_group"];

function triggersOf(text: string): Set<string> {
    const block = /^on:\n([\s\S]*?)^\S/m.exec(`${text}\nend`);
    return block === null
        ? new Set()
        : new Set(
              [...(block[1] ?? "").matchAll(/^ {2}([a-z_]+):/gm)].map(
                  (m) => m[1] ?? "",
              ),
          );
}

function cancels(text: string): string | null {
    const block = /^concurrency:\n([\s\S]*?)(?=^\S|(?![\s\S]))/m.exec(text);
    if (block === null) return null;
    const value = /cancel-in-progress: *(.+)/.exec(block[1] ?? "");
    return value === null ? "false" : (value[1] ?? "").trim();
}

function momentFaults(name: string, text: string): string[] {
    if (text.slice(0, 2000).includes("DISABLED")) return [];
    const cancel = cancels(text);
    if ([...triggersOf(text)].some((e) => CHECK_EVENTS.includes(e))) {
        if (cancel === null || cancel === "false")
            return [
                `${name}: a check of pull requests cancels the run a newer push supersedes; add concurrency with cancel-in-progress`,
            ];
        return [];
    }
    if (cancel !== null && cancel !== "false")
        return [
            `${name}: a workflow that is not a check of pull requests never cancels a run in progress; set cancel-in-progress: false`,
        ];
    return [];
}

verifies(
    "workflowsCancelOnlySupersededCheckRuns",
    () => {
        expect(
            yml().flatMap((n) => momentFaults(n, read(join(WORKFLOWS, n)))),
        ).toEqual([]);
    },
    () => {
        const check = "on:\n  pull_request:\n\njobs:\n";
        expect(momentFaults("a.yml", check).length).toBeGreaterThan(0);
        expect(
            momentFaults(
                "a.yml",
                check.replace(
                    "\njobs",
                    "\nconcurrency:\n  group: x\n  cancel-in-progress: false\njobs",
                ),
            ).length,
        ).toBeGreaterThan(0);
        expect(
            momentFaults(
                "a.yml",
                check.replace(
                    "\njobs",
                    "\nconcurrency:\n  group: x\n  cancel-in-progress: true\njobs",
                ),
            ),
        ).toEqual([]);
        const release =
            "on:\n  workflow_dispatch:\n\nconcurrency:\n  group: x\n  cancel-in-progress: true\njobs:\n";
        expect(momentFaults("b.yml", release).length).toBeGreaterThan(0);
        expect(momentFaults("b.yml", release.replace("true", "false"))).toEqual(
            [],
        );
    },
);

// ---- taskRunnerVersionIsTheSameEverywhere ---------------------------------------------

interface DevContainer {
    readonly features?: Readonly<
        Record<string, { readonly version?: string } | null>
    >;
}

function runnerVersions(): Map<string, string[]> {
    const found = new Map<string, string[]>();
    const add = (version: string, where: string): void =>
        void found.set(version, [...(found.get(version) ?? []), where]);
    for (const name of yml())
        for (const m of read(join(WORKFLOWS, name)).matchAll(
            /mise-version: *([0-9.]+)/g,
        ))
            add(m[1] ?? "", name);
    const container = JSON.parse(
        read(join(MONOREPO, ".devcontainer", "devcontainer.json")),
    ) as DevContainer;
    for (const [feature, options] of Object.entries(container.features ?? {}))
        if (feature.includes("/mise"))
            add(options?.version ?? "?", "devcontainer.json");
    return found;
}

const versionFaults = (found: ReadonlyMap<string, string[]>): string[] =>
    found.size === 1
        ? []
        : [
              `one version of the task runner everywhere; set every pin to one of ${JSON.stringify([...found.keys()].toSorted())}`,
          ];

verifies(
    "taskRunnerVersionIsTheSameEverywhere",
    () => {
        expect(versionFaults(runnerVersions())).toEqual([]);
    },
    () => {
        expect(
            versionFaults(
                new Map([
                    ["2026.11.16", ["ci.yml"]],
                    ["2026.11.10", ["devcontainer.json"]],
                ]),
            ).length,
        ).toBeGreaterThan(0);
        expect(
            versionFaults(
                new Map([["2026.11.16", ["ci.yml", "devcontainer.json"]]]),
            ),
        ).toEqual([]);
    },
);

// ---- testsDeclareTheirIndependence --------------------------------------------------------

const WRITERS =
    /\b(mkdirSync|writeFileSync|appendFileSync|rmSync|unlinkSync|symlinkSync|copyFileSync|renameSync)\(/;
const UNIQUE =
    /\b(randomUUID|mkdtempSync|mkdtemp|tmpdir|randomBytes|randomInt|tempDir|temp|scratch\w*|makeRepo|StandIns|dir|tmp)\b/;

/** The tests that write below the repository (a path built from the folder of the test) with no unique name: neither a uuid nor a temporary directory. */
function sharedNameFaults(source: string): string[] {
    const faults: string[] = [];
    const blocks = source.split(/^(?=\s*(?:test|verifies|fitness|pair)\()/m);
    for (const block of blocks.filter((b) =>
        /^\s*(?:test|verifies|fitness|pair)\(/.test(b),
    )) {
        const name = /["'`](test_[a-z0-9_]+|[A-Za-z][A-Za-z0-9 _-]*)["'`]/.exec(
            block,
        )?.[1];
        if (name === undefined || !WRITERS.test(block)) continue;
        if (
            /\b(ROOT|MONOREPO|SHARED|import\.meta\.dirname)\b/.test(block) &&
            !UNIQUE.test(block)
        )
            faults.push(name);
    }
    return faults;
}

function testFiles(directory: string): string[] {
    return readdirSync(directory, { withFileTypes: true }).flatMap((e) =>
        e.isDirectory()
            ? testFiles(join(directory, e.name))
            : e.name.endsWith(".test.ts")
              ? [join(directory, e.name)]
              : [],
    );
}

pair(
    "test_tests_declare_their_independence",
    () => {
        const faults = Object.fromEntries(
            testFiles(join(SHARED, "tools", "tests"))
                .map((p) => [p, sharedNameFaults(read(p))] as const)
                .filter(([, found]) => found.length > 0),
        );
        expect(faults).toEqual({});
    },
    () => {
        const fixed =
            'test("a", () => {\n  mkdirSync(join(ROOT, ".cache", "fixed"));\n});\n';
        const unique =
            'test("a", () => {\n  mkdirSync(join(ROOT, ".cache", randomUUID()));\n});\ntest("b", () => {\n  writeFileSync(join(tmpdir(), "x"), "x");\n});\n';
        expect(sharedNameFaults(fixed)).toEqual(["a"]);
        expect(sharedNameFaults(unique)).toEqual([]);
    },
);

// ---- workersFollowTheDeclaredCapacity ---------------------------------------------------

/** What is wrong with the worker count a test command asks of its runner: `--maxWorkers N` (vitest) or `-n N` (xdist). */
function workersFaults(command: string, maximum: number): string[] {
    const found = [
        ...command.matchAll(
            /(?:^|\s)(?:-n|--numprocesses|--maxWorkers|--max-workers)[ =](\S+)/g,
        ),
    ].map((m) => m[1] ?? "");
    return [
        ...found
            .filter((c) => !/^\d+$/.test(c))
            .map((c) => `${c}: not a declared number`),
        ...found
            .filter((c) => /^\d+$/.test(c) && Number(c) > maximum)
            .map((c) => `${c} workers, over the ${maximum} declared`),
    ];
}

verifies(
    "workersFollowTheDeclaredCapacity",
    () => {
        const { value, unit } = readThreshold(
            join(SHARED, "requirements"),
            "workersFollowTheDeclaredCapacity",
            "maxTestWorkers",
        );
        expect(unit).toBeNull();
        const tasks = (
            parseTomlText("mise.toml", read(join(SHARED, "mise.toml"))) as {
                tasks: Record<string, { run: string | string[] }>;
            }
        ).tasks;
        const run = [tasks["test"]?.run ?? ""].flat().join("\n");
        expect(workersFaults(run, Number(value))).toEqual([]);
        expect(run, "the test task runs no workers").toMatch(
            /(?:-n|--maxWorkers)[ =]\d/,
        );
    },
    () => {
        expect(workersFaults("vitest run --maxWorkers 4", 4)).toEqual([]);
        expect(workersFaults("uv run pytest -n 4 tests", 4)).toEqual([]);
        expect(
            workersFaults("vitest run --maxWorkers auto", 4).length,
        ).toBeGreaterThan(0);
        expect(workersFaults("pytest -n 8 tests", 4).length).toBeGreaterThan(0);
        expect(
            workersFaults("pytest --numprocesses=logical", 4).length,
        ).toBeGreaterThan(0);
    },
);

// ---- checkTaskScansHistoryForCommittedSecrets ---------------------------------------------

const BIN = join(SHARED, "tools", "src", "bin", "secrets-check.ts");
const GIT = [
    "-c",
    "commit.gpgsign=false",
    "-c",
    "user.name=t",
    "-c",
    "user.email=t@t.test",
];
const git = (directory: string, ...args: string[]): string => {
    const all = [...GIT, "-C", directory, ...args];
    const result = commandRunner.run("git", all);
    if (result.status !== 0)
        throw new Error(`git ${all.join(" ")} failed: ${result.stderr}`);
    return result.stdout;
};
const scan = (directory: string, bin = BIN) =>
    commandRunner.run(process.execPath, [bin, directory]);
const out = (r: { stdout: string; stderr: string }): string =>
    r.stdout + r.stderr;

/** A GitHub-token-shaped value, made now: no secret-shaped literal is written here. */
function secretValue(): string {
    const alphabet =
        "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    return `ghp_${Array.from({ length: 36 }, () => alphabet[randomInt(alphabet.length)]).join("")}`;
}

function repository(directory: string, ...files: [string, string][]): string {
    mkdirSync(directory, { recursive: true });
    git(directory, "init", "--quiet", "--initial-branch=main");
    for (const [name, content] of files) {
        writeFileSync(join(directory, name), content);
        git(directory, "add", name);
        git(directory, "commit", "--quiet", "-m", `write ${name}`);
    }
    return directory;
}

verifies(
    "checkTaskScansHistoryForCommittedSecrets",
    () => {
        const dir = mkdtempSync(join(tmpdir(), "secrets-"));
        const result = scan(
            repository(join(dir, "clean"), ["a.txt", "nothing here\n"]),
        );
        expect(result.status, out(result)).toBe(0);
    },
    () => {
        const dir = mkdtempSync(join(tmpdir(), "secrets-"));
        const value = secretValue();
        const leaked = repository(
            join(dir, "leaked"),
            ["token.txt", `token = ${value}\n`],
            ["token.txt", "removed\n"],
        );
        const result = scan(leaked);
        expect(
            result.status,
            "a secret removed from the files is still in the history",
        ).not.toBe(0);
        expect(out(result), "the value is redacted").not.toContain(value);
        const shallow = join(dir, "shallow");
        const clone = [
            "clone",
            "--quiet",
            "--depth",
            "1",
            `file://${leaked}`,
            shallow,
        ];
        const cloned = commandRunner.run("git", clone);
        if (cloned.status !== 0)
            throw new Error(`git ${clone.join(" ")} failed: ${cloned.stderr}`);
        const refused = scan(shallow);
        expect(refused.status).not.toBe(0);
        expect(refused.stderr).toContain("shallow");
        const empty = join(dir, "empty");
        mkdirSync(empty);
        git(empty, "init", "--quiet");
        expect(scan(empty).status, "an empty history was not scanned").not.toBe(
            0,
        );
    },
);

const neverPrintsItsValue = {
    holds: () => {
        const dir = mkdtempSync(join(tmpdir(), "secrets-"));
        const value = secretValue();
        const result = scan(
            repository(join(dir, "leaked"), [
                "token.txt",
                `token = ${value}\n`,
            ]),
        );
        expect(result.status).not.toBe(0);
        expect(out(result)).toContain("leaks found: 1");
        expect(out(result)).not.toContain(value);
        expect(out(result), "not even a part of it").not.toContain(
            value.slice(0, 12),
        );
    },
    detects: () => {
        const dir = mkdtempSync(join(tmpdir(), "secrets-"));
        const text = read(
            join(SHARED, "tools", "src", "bin", "secrets-check.ts"),
        );
        const unredacted = text
            .replace('"--redact"', '"--verbose"')
            .replace(
                "../../../core/src/index.ts",
                join(SHARED, "core", "src", "index.ts"),
            );
        expect(unredacted).not.toBe(text);
        const task = join(dir, "check.ts");
        writeFileSync(task, unredacted);
        chmodSync(task, 0o755);
        const value = secretValue();
        const result = scan(
            repository(join(dir, "leaked"), [
                "token.txt",
                `token = ${value}\n`,
            ]),
            task,
        );
        expect(
            out(result),
            "a verbose scan without --redact prints the secret",
        ).toContain(value);
    },
};

verifies(
    "aSecretFindingNeverPrintsItsValue",
    neverPrintsItsValue.holds,
    neverPrintsItsValue.detects,
);
pair(
    "test_a_secret_finding_never_prints_its_value_scan",
    neverPrintsItsValue.holds,
    neverPrintsItsValue.detects,
);

// ---- infrastructureCodeIsScannedForMisconfiguration -----------------------------------------

const OPEN_FIREWALL = `resource "aws_security_group" "open" {
  name = "open"
  ingress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
`;
const trivy = (directory: string) =>
    commandRunner.run(
        "trivy",
        ["config", "--quiet", "--exit-code", "1", "--skip-dirs", ".cache", "."],
        { cwd: directory },
    );

verifies(
    "infrastructureCodeIsScannedForMisconfiguration",
    () => {
        const result = trivy(join(MONOREPO, "infrastructure"));
        expect(result.status, out(result)).toBe(0);
        expect(read(join(MONOREPO, "infrastructure", "mise.toml"))).toContain(
            "trivy config --quiet --exit-code 1",
        );
        expect(
            readFileSync(
                join(MONOREPO, "infrastructure", ".trivyignore"),
                "utf8",
            ).length,
        ).toBeGreaterThan(0);
    },
    () => {
        const dir = mkdtempSync(join(tmpdir(), "trivy-"));
        writeFileSync(join(dir, "main.tf"), OPEN_FIREWALL);
        expect(trivy(dir).status).not.toBe(0);
        writeFileSync(
            join(dir, ".trivyignore"),
            "# a reason, then the id\nAWS-0107 exp:2099-01-01\nAWS-0099\nAWS-0124\n",
        );
        expect(trivy(dir).status).toBe(0);
    },
);

// ---- the checks of the workflows as text: the one task, the security workflows, the release ----------

const missing = (text: string, ...needles: string[]): string[] =>
    needles.filter((n) => !text.includes(n));

/** What a workflow lacks to run on a pull request and on a schedule. */
const scheduleFaults = (text: string): string[] =>
    ["pull_request", "schedule"].filter((e) => !triggersOf(text).has(e));

interface MiseTasks {
    readonly tasks: Record<string, { readonly depends?: readonly string[] }>;
    readonly tools: Record<string, string>;
}

/** The check task, the task of the workflows, the reusable workflow and the pins of the tools. */
function taskFaults(
    mise: MiseTasks,
    task: string,
    workflow: string,
    pins: string,
): string[] {
    const faults: string[] = [];
    if (!(mise.tasks["root:check"]?.depends ?? []).includes("workflows:check"))
        faults.push("the root check task does not run workflows:check");
    for (const command of ["actionlint", "zizmor", "workflow-guards"])
        if (!task.includes(command))
            faults.push(`the workflows task does not run ${command}`);
    if (!/^\s+task: root:check$/m.test(workflow))
        faults.push("the workflow of the checks does not run the root check");
    for (const tool of ["actionlint", "zizmor"]) {
        if (!/^\d+\.\d+\.\d+$/.test(mise.tools[tool] ?? ""))
            faults.push(`${tool} is not pinned to an exact version`);
        if (!pins.includes(`[[tools.${tool}]]`))
            faults.push(`${tool} is not in the lock file`);
    }
    return faults;
}

verifies(
    "workflowsCheckedAsOne",
    () => {
        const mise = parseTomlText(
            "mise.toml",
            read(join(MONOREPO, "mise.toml")),
        ) as MiseTasks;
        const task = read(
            join(SHARED, "tools", "src", "bin", "workflows-check.ts"),
        );
        expect(
            taskFaults(
                mise,
                task,
                read(join(WORKFLOWS, "ci.yml")),
                read(join(MONOREPO, "mise.lock")),
            ),
        ).toEqual([]);
    },
    () => {
        const mise: MiseTasks = {
            tasks: { "root:check": { depends: ["workflows:check"] } },
            tools: { actionlint: "1.7.12", zizmor: "1.33.1" },
        };
        const task = "actionlint\nzizmor\nworkflow-guards";
        const workflow = "      task: root:check\n";
        const pins = "[[tools.actionlint]]\n[[tools.zizmor]]\n";
        expect(taskFaults(mise, task, workflow, pins)).toEqual([]);
        const bad = (m: MiseTasks, t: string, w: string, p: string): void => {
            expect(taskFaults(m, t, w, p).length).toBeGreaterThan(0);
        };
        bad(
            { ...mise, tasks: { "root:check": { depends: [] } } },
            task,
            workflow,
            pins,
        );
        bad(mise, "actionlint\nzizmor", workflow, pins);
        bad(mise, task, "", pins);
        bad(
            { ...mise, tools: { actionlint: "latest", zizmor: "1.33.1" } },
            task,
            workflow,
            pins,
        );
        bad(
            { ...mise, tools: { actionlint: "1.7", zizmor: "1.33.1" } },
            task,
            workflow,
            pins,
        );
        bad(mise, task, workflow, "[[tools.actionlint]]\n");
    },
);

verifies(
    "parsersAreFuzzedOnChangeAndWeekly",
    () => {
        const text = read(join(WORKFLOWS, "fuzzing.yml"));
        expect(scheduleFaults(text)).toEqual([]);
        expect(
            missing(text, "google/clusterfuzzlite/actions/run_fuzzers@"),
        ).toEqual([]);
    },
    () => {
        const text = read(join(WORKFLOWS, "fuzzing.yml"));
        expect(
            scheduleFaults(
                text.replace("  schedule:\n    - cron: 11 3 * * 4\n", ""),
            ),
        ).toEqual(["schedule"]);
        expect(
            missing(
                text.replaceAll("run_fuzzers", "run_other"),
                "clusterfuzzlite/actions/run_fuzzers@",
            ).length,
        ).toBeGreaterThan(0);
    },
);

const zapRuleFaults = (text: string): string[] => {
    const faults: string[] = [];
    let previous = "";
    text.split("\n").forEach((line, index) => {
        if (
            line.trim() !== "" &&
            !line.startsWith("#") &&
            !previous.startsWith("#")
        )
            faults.push(
                `line ${index + 1}: an accepted finding has no reason above it`,
            );
        previous = line;
    });
    return faults;
};

verifies(
    "publicEndpointsAreScannedDynamically",
    () => {
        const dir = mkdtempSync(join(tmpdir(), "zap-"));
        mkdirSync(join(dir, "services", "a"), { recursive: true });
        writeFileSync(
            join(dir, "services", "a", "wrangler.jsonc"),
            '{\n  // "AUDIENCE" in a comment is not read\n  "vars": {\n    "AUDIENCE": "https://one.example.test",\n  },\n}\n',
        );
        const bin = join(SHARED, "tools", "src", "bin", "show-zap-targets.ts");
        const result = commandRunner.run(process.execPath, [bin], {
            cwd: dir,
            env: {
                PATH: process.env["PATH"] ?? "",
                ZAP_SITE_URLS:
                    "https://site.example.test https://other.example.test/path",
            },
        });
        expect(result.status, result.stderr).toBe(0);
        const [key, value] = result.stdout.trim().split("=", 2);
        expect(key).toBe("targets");
        expect((JSON.parse(value ?? "[]") as string[]).toSorted()).toEqual([
            "https://one.example.test",
            "https://other.example.test/path",
            "https://site.example.test",
        ]);
        expect(
            missing(
                read(join(WORKFLOWS, "zap.yml")),
                "fail_action: false",
                "schedule:",
                "mise run //:zap:list-targets",
            ),
        ).toEqual([]);
        expect(
            zapRuleFaults(read(join(MONOREPO, ".github", "zap", "rules.tsv"))),
        ).toEqual([]);
        const empty = mkdtempSync(join(tmpdir(), "zap-"));
        expect(
            commandRunner
                .run(process.execPath, [bin], {
                    cwd: empty,
                    env: { PATH: process.env["PATH"] ?? "" },
                })
                .stdout.trim(),
        ).toBe("targets=[]");
    },
    () => {
        const dir = mkdtempSync(join(tmpdir(), "zap-"));
        mkdirSync(join(dir, "services", "a"), { recursive: true });
        writeFileSync(
            join(dir, "services", "a", "wrangler.jsonc"),
            '{\n  "vars": { "AUDIENCE": "http://plain.example.test" },\n}\n',
        );
        const bin = join(SHARED, "tools", "src", "bin", "show-zap-targets.ts");
        expect(
            commandRunner.run(process.execPath, [bin], { cwd: dir }).status,
        ).not.toBe(0);
        const injected = commandRunner.run(process.execPath, [bin], {
            cwd: mkdtempSync(join(tmpdir(), "zap-")),
            env: {
                PATH: process.env["PATH"] ?? "",
                ZAP_SITE_URLS: 'https://a.example.test"],"x":["',
            },
        });
        expect(injected.status).not.toBe(0);
        expect(
            zapRuleFaults("10020\tIGNORE\t(Anti-clickjacking)\n").length,
        ).toBeGreaterThan(0);
        expect(
            zapRuleFaults(
                "# accepted: not framed by design\n10020\tIGNORE\t(x)\n",
            ),
        ).toEqual([]);
    },
);

/** Every workflow of the monorepo, by file name. */
const allWorkflows = (): Map<string, string> =>
    new Map(yml().map((n) => [n, read(join(WORKFLOWS, n))]));

/** The composite actions of the monorepo, by the `uses:` that names them. */
const localActions = (): Map<string, string> => {
    const root = join(MONOREPO, ".github", "actions");
    return new Map(
        readdirSync(root).map((n) => [
            `./.github/actions/${n}`,
            read(join(root, n, "action.yml")),
        ]),
    );
};

verifies(
    "releasedArtefactsCarryProvenanceAndBillOfMaterials",
    () => {
        expect(releaseFaults(allWorkflows(), localActions())).toEqual([]);
        expect(
            missing(
                read(join(WORKFLOWS, "publish.yml")),
                "mise run //:release:sign",
            ),
        ).toEqual([]);
    },
    () => {
        const workflows = allWorkflows();
        const actions = localActions();
        const without = (file: string, from: string, to: string): string[] =>
            releaseFaults(
                new Map([
                    ...workflows,
                    [file, (workflows.get(file) ?? "").replaceAll(from, to)],
                ]),
                actions,
            );
        // The image: its bill of materials no longer attested.
        expect(
            without("publish.yml", "sbom-path:", "subject-path:").join("\n"),
        ).toMatch(/publish\.yml: job (copy|attest) .*bill of materials/);
        // A Worker: the deploy no longer joined to the job that attests its bundle.
        expect(
            without(
                "deploy-status.yml",
                "    needs:\n      - attest\n",
                "",
            ).join("\n"),
        ).toMatch(/deploy-status\.yml: job deploy .*provenance/);
        // A site: its provenance gone from the reusable workflow, or a caller that turns it off.
        expect(
            without(
                "site.yml",
                "actions/attest-build-provenance@",
                "actions/other@",
            ).join("\n"),
        ).toMatch(/site\.yml: job publish .*provenance/);
        expect(
            without("www-site.yml", "attest: true", "attest: false").join("\n"),
        ).toMatch(/www-site\.yml: job publish-www .*attest: true/);
        // A publication of a site without its prefix is the live site, a release again.
        expect(
            without("site-preview.yml", "prefix:", "unused:").join("\n"),
        ).toMatch(/site-preview\.yml: job preview .*provenance/);
        // The composite action of the Workers without its SBOM attestation.
        const bare = new Map(actions);
        bare.set(
            "./.github/actions/attest-worker",
            (actions.get("./.github/actions/attest-worker") ?? "").replace(
                /sbom-path:.*\n/,
                "",
            ),
        );
        expect(releaseFaults(workflows, bare).join("\n")).toMatch(
            /deploy-build-cache\.yml: job attest .*bill of materials/,
        );
    },
);

verifies(
    "codeScanningRunsOnEveryChangeAndWeekly",
    () => {
        expect(
            codeScanningFaults(
                read(join(WORKFLOWS, "codeql.yml")),
                repositoryFiles(MONOREPO),
            ),
        ).toEqual([]);
    },
    () => {
        const codeql = read(join(WORKFLOWS, "codeql.yml"));
        const files = repositoryFiles(MONOREPO);
        expect(
            codeScanningFaults(codeql, [...files, "tools/new.py"]).join("\n"),
        ).toMatch(/language python .* not in the matrix/);
        expect(
            codeScanningFaults(
                codeql.replace(/^ {2}merge_group:.*\n/m, ""),
                files,
            ).join("\n"),
        ).toMatch(/no merge_group trigger/);
        expect(
            codeScanningFaults(
                codeql.replace(/^ {2}schedule:\n( {4}.*\n)+/m, ""),
                files,
            ).join("\n"),
        ).toMatch(/no schedule trigger/);
        expect(
            codeScanningFaults(
                codeql.replace(/^ {2}pull_request:.*\n( {4}.*\n)*/m, ""),
                files,
            ).join("\n"),
        ).toMatch(/no pull_request trigger/);
    },
);

verifies(
    "artefactsAndDependenciesAreScannedForKnownVulnerabilities",
    () => {
        const osv = read(join(WORKFLOWS, "osv-scanner.yml"));
        expect(scheduleFaults(osv)).toEqual(["pull_request"]);
        for (const lock of ["package-lock.json", "pnpm-lock.yaml"]) {
            expect(readFileSync(join(MONOREPO, lock)).length).toBeGreaterThan(
                0,
            );
            expect(missing(osv, `--lockfile=${lock}`, "upload-sarif")).toEqual(
                [],
            );
        }
        expect(
            missing(
                read(join(WORKFLOWS, "weekly.yml")),
                "task: vulnerabilities:scan",
            ),
        ).toEqual([]);
    },
    () => {
        const osv = read(join(WORKFLOWS, "osv-scanner.yml"));
        expect(
            missing(
                osv.replace("--lockfile=pnpm-lock.yaml", ""),
                "--lockfile=pnpm-lock.yaml",
            ).length,
        ).toBeGreaterThan(0);
        expect(
            scheduleFaults(osv.replace("  schedule:\n", "  push:\n")),
        ).toEqual(["pull_request", "schedule"]);
    },
);

verifies(
    "aPreviewIsNeverAttested",
    () => {
        expect(previewFaults(allWorkflows(), localActions())).toEqual([]);
    },
    () => {
        const workflows = allWorkflows();
        const actions = localActions();
        const preview = workflows.get("site-preview.yml") ?? "";
        const with_ = (text: string): string[] =>
            previewFaults(
                new Map([...workflows, ["site-preview.yml", text]]),
                actions,
            );
        // A preview job that may write attestations.
        expect(
            with_(
                preview.replace(
                    "      pull-requests: write\n",
                    "      pull-requests: write\n      attestations: write\n",
                ),
            ).join("\n"),
        ).toMatch(/site-preview\.yml: job preview .*never attested/);
        // A preview job that attests its provenance.
        expect(
            with_(
                preview.replace(
                    "      - name: Say where the preview is\n",
                    "      - uses: actions/attest-build-provenance@0000000000000000000000000000000000000000\n      - name: Say where the preview is\n",
                ),
            ).join("\n"),
        ).toMatch(/site-preview\.yml: job preview .*never attested/);
    },
);

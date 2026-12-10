// What was the shell of a workflow step and is now a typed command or a line of a generated workflow:
// the one required check, the secrets of a deploy, the order of migration and deploy, the report of a
// changed handover, the summary flag, the key of a cache, the login of a release, the smoke test and the
// rollback. The commands run against stand-ins of the tools they call, so nothing real starts; the shape
// of a workflow is read from the generated file. Each companion hands the check a wrong input.
import { commandRunner } from "../../../core/src/process.ts";
import {
    chmodSync,
    existsSync,
    mkdirSync,
    mkdtempSync,
    readdirSync,
    readFileSync,
    statSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { expect, test } from "vitest";

import { parseYamlText } from "../../../core/src/index.ts";
import { verifies } from "../../../core/src/testing.ts";
import { valueOf } from "../../../../.github/tools/src/cache-key.ts";
import {
    handoverChangedOutput,
    handoverPaths,
    isNotEmpty,
    summaryFoundOutput,
} from "../../../../.github/tools/src/pipeline.ts";
import { loginTo } from "../../../../.github/tools/src/release.ts";
import {
    removeSecretsFile,
    smoke,
    storageSecrets,
    writeSecretsFile,
    type Ask,
    type Reply,
    type WorkerName,
} from "../../../../.github/tools/src/worker.ts";
import { MONOREPO } from "../helpers/model.ts";
import { pair } from "../helpers/pair.ts";
import { StandIns } from "../helpers/standins.ts";

const WORKFLOWS = join(MONOREPO, ".github", "workflows");
const DEPLOY_BIN = join(
    MONOREPO,
    ".github",
    "tools",
    "src",
    "bin",
    "worker-deploy.ts",
);
const WORKERS = ["build-cache", "sites", "status"] as const;

type Mapping = Record<string, unknown>;
const mapping = (value: unknown): Mapping =>
    typeof value === "object" && value !== null && !Array.isArray(value)
        ? (value as Mapping)
        : {};
const list = (value: unknown): unknown[] =>
    Array.isArray(value) ? (value as unknown[]) : [];
const workflow = (name: string): Mapping =>
    mapping(parseYamlText(name, readFileSync(join(WORKFLOWS, name), "utf8")));
const tempDirectory = (): string => mkdtempSync(join(tmpdir(), "shell-"));

// ---- theRequiredCheckFailsOnAFailedOrCancelledJob -----------------------------------------

/** Why the one required check could pass with a red job, or [] when it cannot. */
export function requiredJobFaults(ci: Mapping): string[] {
    const jobs = mapping(ci["jobs"]);
    const required = mapping(jobs["required"]);
    const others = Object.keys(jobs).filter((id) => id !== "required");
    const faults: string[] = [];
    if (required["if"] !== "always()")
        faults.push("required does not run when a job it needs failed");
    const judge = list(required["steps"])
        .map(mapping)
        .find((step) =>
            String(step["uses"] ?? "").startsWith("re-actors/alls-green@"),
        );
    if (
        judge === undefined ||
        mapping(judge["with"])["jobs"] !== "${{ toJSON(needs) }}"
    )
        faults.push("required does not judge the results of the jobs it needs");
    const needed = new Set(list(required["needs"]).map(String));
    const missing = others.filter((id) => !needed.has(id));
    if (missing.length > 0)
        faults.push(`required does not need ${missing.join(", ")}`);
    return faults;
}

verifies(
    "theRequiredCheckFailsOnAFailedOrCancelledJob",
    () => {
        expect(requiredJobFaults(workflow("ci.yml"))).toEqual([]);
    },
    () => {
        const real = (): Mapping =>
            JSON.parse(JSON.stringify(workflow("ci.yml"))) as Mapping;
        const required = (ci: Mapping): Mapping =>
            mapping(mapping(ci["jobs"])["required"]);
        const success = real();
        required(success)["if"] = "success()";
        const blind = real();
        mapping(
            mapping(list(required(blind)["steps"]).map(mapping)[1])["with"],
        )["jobs"] = "{}";
        const unneeded = real();
        required(unneeded)["needs"] = list(required(unneeded)["needs"]).slice(
            1,
        );
        for (const broken of [success, blind, unneeded])
            expect(
                requiredJobFaults(broken),
                "a required check that passes a red job",
            ).not.toEqual([]);
    },
);

// ---- the secrets of a deploy ---------------------------------------------------------------

const FULL: Record<(typeof storageSecrets)[number], string> = {
    R2_ACCOUNT_ID: "account",
    R2_PARENT_ACCESS_KEY_ID: "key-id",
    R2_PARENT_SECRET_ACCESS_KEY: "s3cr3t-value",
};

type Write = (
    values: Record<(typeof storageSecrets)[number], string>,
    directory: string,
) => string;

/** What is wrong with the way the secrets are handed to the Worker, or [] when nothing. */
export function secretsFileFaults(
    write: Write,
    remove: (file: string) => void,
): string[] {
    const runner = tempDirectory();
    const file = write(FULL, runner);
    const faults: string[] = [];
    if ((statSync(file).mode & 0o777) !== 0o600)
        faults.push("the file is readable by others");
    if (
        JSON.stringify(JSON.parse(readFileSync(file, "utf8"))) !==
        JSON.stringify(FULL)
    )
        faults.push("the file does not hold the secrets");
    if (!file.startsWith(runner))
        faults.push("the file is inside the checkout");
    remove(file);
    if (existsSync(file))
        faults.push("the file is not removed when the step ends");
    return faults;
}

/** Runs the deploy command of a Worker against a stand-in of `npx`, which records what the file looked like while the Worker was being deployed. */
function deployThroughTheCommand(
    worker: WorkerName,
    env: Record<string, string>,
    npx: string,
) {
    const directory = tempDirectory();
    const stand = new StandIns(directory);
    stand.add("npx", npx);
    const runner = join(directory, "runner");
    mkdirSync(runner);
    const result = stand.run([process.execPath, DEPLOY_BIN, worker], {
        cwd: MONOREPO,
        env: { RUNNER_TEMP: runner, ...env },
    });
    return { stand, runner, directory, result };
}

const RECORD_THE_FILE = `f="\${@: -1}"
stat -c '%a' "$f" > "$FAKE_DIR/mode"
cat "$f" > "$FAKE_DIR/content"
echo "$f" > "$FAKE_DIR/path"
`;

verifies(
    "theSecretsReachTheWorkerThroughAPrivateFile",
    () => {
        expect(secretsFileFaults(writeSecretsFile, removeSecretsFile)).toEqual(
            [],
        );
        const { stand, runner, directory, result } = deployThroughTheCommand(
            "build-cache",
            FULL,
            RECORD_THE_FILE,
        );
        expect(result.status, result.stderr).toBe(0);
        expect(stand.calls("npx")[0]).toMatch(
            /^wrangler deploy --secrets-file /,
        );
        expect(readFileSync(join(directory, "mode"), "utf8").trim()).toBe(
            "600",
        );
        expect(
            JSON.parse(readFileSync(join(directory, "content"), "utf8")),
        ).toEqual(FULL);
        const path = readFileSync(join(directory, "path"), "utf8").trim();
        expect(path.startsWith(runner)).toBe(true);
        expect(existsSync(path)).toBe(false);
        const printed =
            result.stdout + result.stderr + stand.calls("npx").join("");
        expect(
            printed,
            "a secret is printed or passed as an argument",
        ).not.toContain("s3cr3t-value");
    },
    () => {
        const open: Write = (values, directory) => {
            const file = writeSecretsFile(values, directory);
            chmodSync(file, 0o644);
            return file;
        };
        expect(secretsFileFaults(open, removeSecretsFile)).toContain(
            "the file is readable by others",
        );
        expect(secretsFileFaults(writeSecretsFile, () => undefined)).toContain(
            "the file is not removed when the step ends",
        );
        const inCheckout: Write = (values) =>
            writeSecretsFile(values, process.cwd());
        expect(secretsFileFaults(inCheckout, removeSecretsFile)).toContain(
            "the file is inside the checkout",
        );
    },
);

verifies(
    "anEmptySecretStopsTheDeployBeforeWrangler",
    () => {
        for (const missing of storageSecrets) {
            const { stand, runner, result } = deployThroughTheCommand(
                "build-cache",
                { ...FULL, [missing]: "" },
                RECORD_THE_FILE,
            );
            expect(result.status, missing).not.toBe(0);
            expect(result.stderr).toContain(missing);
            expect(stand.calls("npx")).toEqual([]);
            expect(readdirSync(runner), "no file is left behind").toEqual([]);
        }
    },
    () => {
        // Without the guard the deploy would go ahead with an empty value: the guard is what the command reads the values through.
        const unguarded = (env: Record<string, string>) =>
            storageSecrets.map((name) => env[name] ?? "");
        expect(unguarded({ ...FULL, R2_ACCOUNT_ID: "" })).toContain("");
        const { stand, result } = deployThroughTheCommand(
            "build-cache",
            { ...FULL, R2_ACCOUNT_ID: "" },
            RECORD_THE_FILE,
        );
        expect(result.status).not.toBe(0);
        expect(stand.calls("npx")).toEqual([]);
    },
);

// ---- the migrations are applied before the code that needs them ---------------------------

const MIGRATE_ORDER = [
    "wrangler d1 migrations apply status --remote",
    "wrangler deploy",
];

/** What the deploy of the status Worker asked of `npx`, in order. */
function statusCalls(npx: string): { calls: string[]; status: number | null } {
    const { stand, result } = deployThroughTheCommand("status", {}, npx);
    return { calls: stand.calls("npx"), status: result.status };
}

verifies(
    "theMigrationsAreAppliedBeforeTheCodeThatNeedsThem",
    () => {
        const done = statusCalls("");
        expect(done.status).toBe(0);
        expect(done.calls).toEqual(MIGRATE_ORDER);
    },
    () => {
        const reversed = [...MIGRATE_ORDER].toReversed();
        expect(reversed).not.toEqual(MIGRATE_ORDER);
        expect(
            statusCalls("").calls,
            "a deploy that came first would be seen here",
        ).not.toEqual(reversed);
    },
);

test("test_the_migrations_are_applied_before_the_code_that_needs_them_failed_migration_stops_the_deploy", () => {
    const done = statusCalls('[ "$2" != d1 ]');
    expect(done.status).not.toBe(0);
    expect(done.calls).toEqual([MIGRATE_ORDER[0]]);
});

// ---- a changed handover is reported by the last commit -------------------------------------

function git(directory: string, ...args: string[]): void {
    const all = [
        "-C",
        directory,
        "-c",
        "user.name=t",
        "-c",
        "user.email=t@e.test",
        "-c",
        "commit.gpgsign=false",
        ...args,
    ];
    const result = commandRunner.run("git", all, { stdio: "ignore" });
    if (result.status !== 0)
        throw new Error(`git ${all.join(" ")} failed: ${result.stderr}`);
}

/** What the report of a changed handover says after a second commit that touches `path`. */
function reported(
    path: string,
    paths: readonly string[] = handoverPaths,
): string {
    const repo = join(tempDirectory(), "repo");
    mkdirSync(repo);
    git(repo, "init", "-q", "-b", "main");
    for (const folder of ["handovers", "apply"]) {
        mkdirSync(join(repo, "secrets", folder), { recursive: true });
        writeFileSync(join(repo, "secrets", folder, "a.yaml"), "a\n");
    }
    writeFileSync(join(repo, "other.txt"), "a\n");
    git(repo, "add", ".");
    git(repo, "commit", "-qm", "first");
    mkdirSync(join(repo, path, ".."), { recursive: true });
    writeFileSync(join(repo, path), "b\n");
    git(repo, "add", ".");
    git(repo, "commit", "-qm", "second");
    return handoverChangedOutput(repo, paths);
}

verifies(
    "aChangedHandoverIsReportedByTheLastCommit",
    () => {
        expect(reported("secrets/handovers/a.yaml")).toBe("changed=true\n");
        expect(reported("secrets/apply/a.yaml")).toBe("changed=true\n");
        expect(reported("other.txt")).toBe("");
        expect(reported("secrets/other.yaml")).toBe("");
    },
    () => {
        const blind = handoverPaths.filter((p) => p !== "secrets/apply");
        expect(blind.length).toBeLessThan(handoverPaths.length);
        expect(
            reported("secrets/apply/a.yaml", blind),
            "a report blind to the apply handovers",
        ).toBe("");
    },
);

// ---- the summary flag ---------------------------------------------------------------------

function summaryFlag(content: string | null, exists = false): string {
    const folder = tempDirectory();
    const file = join(folder, "summary.md");
    if (content !== null) writeFileSync(file, content);
    return exists
        ? `found=${String(existsSync(file))}\n`
        : summaryFoundOutput(file);
}

verifies(
    "theSummaryFlagIsTrueOnlyForANonEmptyFile",
    () => {
        expect(summaryFlag("a summary\n")).toBe("found=true\n");
        expect(summaryFlag("")).toBe("found=false\n");
        expect(summaryFlag(null)).toBe("found=false\n");
        expect(isNotEmpty(join(tempDirectory(), "absent"))).toBe(false);
    },
    () => {
        expect(
            summaryFlag("", true),
            "a step that tests the existence of the file reports an empty summary",
        ).toBe("found=true\n");
        expect(summaryFlag("")).not.toBe(summaryFlag("", true));
    },
);

// ---- every cache key a workflow asks for is not empty --------------------------------------

test("test_every_cache_key_a_workflow_asks_for_is_not_empty_key_is_the_named_line", () => {
    expect(valueOf('A = "1"\nB = "2"\n', "B")).toBe("2");
});

test("test_every_cache_key_a_workflow_asks_for_is_not_empty_empty_when_line_missing", () => {
    expect(valueOf('A = "1"\n', "B")).toBe("");
});

/** (key variable, key file) of every call of check.yml that sets a cache key; the file is the default of check.yml when the call names none. */
function callsOfCheck(text: Mapping, fallback: string): [string, string][] {
    const found: [string, string][] = [];
    for (const job of Object.values(mapping(text["jobs"])).map(mapping)) {
        if (!String(job["uses"] ?? "").endsWith("/check.yml")) continue;
        const inputs = mapping(job["with"]);
        const variable = inputs["cache-key-variable"];
        if (typeof variable === "string" && variable !== "")
            found.push([
                variable,
                String(inputs["cache-key-file"] ?? fallback),
            ]);
    }
    return found;
}

const emptyKeys = (
    asked: readonly (readonly [string, string])[],
    read: (file: string) => string,
): [string, string][] =>
    asked
        .filter(([variable, file]) => valueOf(read(file), variable) === "")
        .map(([variable, file]) => [variable, file]);

verifies(
    "everyCacheKeyAWorkflowAsksForIsNotEmpty",
    () => {
        const fallback = String(
            mapping(
                mapping(mapping(workflow("check.yml")["on"])["workflow_call"])[
                    "inputs"
                ],
            )["cache-key-file"] === undefined
                ? "mise.toml"
                : mapping(
                      mapping(
                          mapping(
                              mapping(workflow("check.yml")["on"])[
                                  "workflow_call"
                              ],
                          )["inputs"],
                      )["cache-key-file"],
                  )["default"],
        );
        const asked = readdirSync(WORKFLOWS)
            .filter((n) => n.endsWith(".yml"))
            .flatMap((n) => callsOfCheck(workflow(n), fallback));
        expect(
            asked.length,
            "the callers of check.yml set a key",
        ).toBeGreaterThan(0);
        expect(
            emptyKeys(asked, (file) =>
                readFileSync(join(MONOREPO, file), "utf8"),
            ),
        ).toEqual([]);
    },
    () => {
        const asked: [string, string][] = [
            ["PINNED", "keys.toml"],
            ["RENAMED", "keys.toml"],
        ];
        expect(emptyKeys(asked, () => 'PINNED = "1"\n')).toEqual([
            ["RENAMED", "keys.toml"],
        ]);
    },
);

// ---- the publish step logs in by stdin -----------------------------------------------------

/** What is wrong with how the login of the release hands the token to the registry tool, or [] when nothing. */
function loginFaults(login: (token: string, actor: string) => void): string[] {
    const directory = tempDirectory();
    const stand = new StandIns(directory);
    stand.add("skopeo", 'cat > "$FAKE_DIR/stdin"');
    const before = process.env["PATH"];
    process.env["PATH"] = stand.env["PATH"] ?? "";
    process.env["FAKE_DIR"] = directory;
    try {
        login("tok-value", "bot");
    } finally {
        process.env["PATH"] = before ?? "";
        delete process.env["FAKE_DIR"];
    }
    const faults: string[] = [];
    if (stand.calls("skopeo").join("").includes("tok-value"))
        faults.push("the token is an argument");
    const stdin = join(directory, "stdin");
    if (
        !existsSync(stdin) ||
        readFileSync(stdin, "utf8").trim() !== "tok-value"
    )
        faults.push("the token does not reach the login by stdin");
    return faults;
}

verifies(
    "thePublishStepLogsInByStdin",
    () => {
        expect(
            loginFaults((token, actor) => loginTo("skopeo", token, actor)),
        ).toEqual([]);
    },
    () => {
        const byArgument = (token: string, actor: string): void => {
            const login = [
                "login",
                "ghcr.io",
                "--username",
                actor,
                "--password",
                token,
            ];
            const result = commandRunner.run("skopeo", login);
            if (result.status !== 0)
                throw new Error(
                    `skopeo ${login.join(" ")} failed: ${result.stderr}`,
                );
        };
        expect(loginFaults(byArgument)).toContain("the token is an argument");
    },
);

// ---- the deploy workflows: a smoke test after the deploy, a rollback when it fails ---------

/** The steps of the job `deploy` of a deploy workflow. */
function deploySteps(worker: string): Mapping[] {
    return list(
        mapping(mapping(workflow(`deploy-${worker}.yml`)["jobs"])["deploy"])[
            "steps"
        ],
    ).map(mapping);
}

const runs = (step: Mapping | undefined, task: string): boolean =>
    String(step?.["run"] ?? "").includes(task);

/** What lacks to a deploy: the smoke test as the step after it and a rollback that follows only the failure of that smoke test. */
export function deployFaults(steps: readonly Mapping[]): string[] {
    const faults: string[] = [];
    const at = steps.findIndex((s) => runs(s, "worker:deploy"));
    const smokeStep = steps[at + 1];
    const rollback = steps[at + 2];
    if (
        at < 0 ||
        !runs(smokeStep, "worker:smoke") ||
        smokeStep?.["id"] !== "smoke"
    )
        faults.push("the step after the deploy is not the smoke test");
    if (!runs(rollback, "worker:rollback"))
        faults.push("the step after the smoke test is not the rollback");
    const condition = String(rollback?.["if"] ?? "");
    if (
        !condition.includes("failure()") ||
        !condition.includes("steps.smoke.outcome == 'failure'")
    )
        faults.push(
            "the rollback does not follow the failure of the smoke test",
        );
    if (steps.slice(0, at + 2).some((s) => runs(s, "worker:rollback")))
        faults.push("a rollback comes before the smoke test");
    return faults;
}

pair(
    "test_the_smoke_test_is_the_step_after_the_deploy_and_the_rollback_follows_its_failure",
    () => {
        for (const worker of WORKERS)
            expect(deployFaults(deploySteps(worker)), worker).toEqual([]);
    },
    () => {
        for (const worker of WORKERS) {
            const steps = deploySteps(worker);
            const at = steps.findIndex((s) => runs(s, "worker:deploy"));
            expect(
                deployFaults([
                    ...steps.slice(0, at + 1),
                    ...steps.slice(at + 2),
                ]),
            ).not.toEqual([]);
            expect(
                deployFaults([
                    ...steps.slice(0, at + 1),
                    steps[at + 2] as Mapping,
                    steps[at + 1] as Mapping,
                    ...steps.slice(at + 3),
                ]),
            ).not.toEqual([]);
            const always = {
                ...(steps[at + 2] as Mapping),
                if: "true",
            };
            expect(
                deployFaults([
                    ...steps.slice(0, at + 2),
                    always,
                    ...steps.slice(at + 3),
                ]),
            ).not.toEqual([]);
        }
    },
);

const holdsASecret = (step: Mapping): boolean =>
    JSON.stringify(step).includes("secrets.") ||
    JSON.stringify(step).includes("CLOUDFLARE_API_TOKEN") ||
    step["env"] !== undefined;

pair(
    "test_the_smoke_test_holds_no_secret",
    () => {
        for (const worker of WORKERS) {
            const smokeStep = deploySteps(worker).find(
                (s) => s["id"] === "smoke",
            );
            expect(smokeStep, worker).toBeDefined();
            expect(holdsASecret(smokeStep as Mapping)).toBe(false);
        }
    },
    () => {
        for (const worker of WORKERS) {
            const smokeStep = deploySteps(worker).find(
                (s) => s["id"] === "smoke",
            );
            expect(
                holdsASecret({
                    ...(smokeStep as Mapping),
                    env: { T: "${{ secrets.CLOUDFLARE_API_TOKEN }}" },
                }),
            ).toBe(true);
        }
    },
);

// ---- the smoke test of each Worker ---------------------------------------------------------

const reply = (status: number, contentType: string, body: string): Reply => ({
    status,
    contentType,
    body,
});

/** Runs the smoke test of a Worker against a Worker that answers every question the same; returns whether it passed and how many questions it asked. */
async function smokeAgainst(
    worker: WorkerName,
    answer: Reply,
): Promise<{ passed: boolean; asked: number }> {
    let asked = 0;
    const ask: Ask = () => {
        asked += 1;
        return Promise.resolve(answer);
    };
    const passed = await smoke(
        worker,
        ask,
        () => Promise.resolve(),
        () => undefined,
        {
            attempts: 6,
            delayMs: 0,
        },
    );
    return { passed, asked };
}

pair(
    "test_the_smoke_test_of_sites_passes_on_a_page_and_fails_on_an_error",
    async () => {
        const page = await smokeAgainst(
            "sites",
            reply(200, "text/html", "<html></html>"),
        );
        expect(page.passed).toBe(true);
        const error = await smokeAgainst(
            "sites",
            reply(503, "text/plain", "not published"),
        );
        expect(error.passed).toBe(false);
        expect(error.asked, "tried again before it gave up").toBe(6);
    },
    async () => {
        expect(
            (await smokeAgainst("sites", reply(500, "text/plain", "error")))
                .passed,
        ).toBe(false);
    },
);

pair(
    "test_the_smoke_test_of_status_checks_the_data_of_the_page",
    async () => {
        expect(
            (
                await smokeAgainst(
                    "status",
                    reply(200, "", '{"host":"cocreiamo.com","paths":[]}'),
                )
            ).passed,
        ).toBe(true);
        expect(
            (await smokeAgainst("status", reply(200, "", '{"error":"x"}')))
                .passed,
        ).toBe(false);
    },
    async () => {
        expect(
            (await smokeAgainst("status", reply(200, "", "{}"))).passed,
        ).toBe(false);
    },
);

pair(
    "test_the_smoke_test_of_build_cache_needs_both_refusals",
    async () => {
        // A Worker that answers 404 not_found to everything fails the question that expects the 401 refusal.
        expect(
            (
                await smokeAgainst(
                    "build-cache",
                    reply(404, "", '{"error":"not_found"}'),
                )
            ).passed,
        ).toBe(false);
    },
    async () => {
        expect(
            (await smokeAgainst("build-cache", reply(500, "", '{"error":"x"}')))
                .passed,
        ).toBe(false);
    },
);

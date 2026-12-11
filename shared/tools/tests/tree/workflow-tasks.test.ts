// The requirements the workflow steps used to carry as typed commands and now carry as lines of mise tasks,
// wrangler and pinned actions: the secrets of a deploy, the migrations before the code, the report of a changed
// handover, the summary flag and the login of a release. A task line is run as written, against stand-ins of the
// tools it calls, so nothing real starts; each companion hands the check a task line with the fault.
import { execFileSync } from "../../../core/src/process.ts";
import {
    existsSync,
    mkdirSync,
    mkdtempSync,
    readFileSync,
    readdirSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import { parseTomlText } from "../../../core/src/load.ts";
import { parseYamlText } from "../../../core/src/index.ts";
import { verifies } from "../../../core/src/testing.ts";
import { StandIns } from "../helpers/standins.ts";

const ROOT = resolve(import.meta.dirname, "../../../..");
type Mapping = Record<string, unknown>;
const mapping = (value: unknown): Mapping =>
    typeof value === "object" && value !== null && !Array.isArray(value)
        ? (value as Mapping)
        : {};
const list = (value: unknown): Mapping[] =>
    Array.isArray(value) ? (value as unknown[]).map(mapping) : [];
const scratch = (): string => mkdtempSync(join(tmpdir(), "task-"));

/** The shell lines of a task of the root mise.toml. */
function taskLines(name: string): string[] {
    const file = join(ROOT, "mise.toml");
    const task = mapping(
        mapping(
            mapping(parseTomlText(file, readFileSync(file, "utf8")))["tasks"],
        )[name],
    );
    const run = task["run"];
    return Array.isArray(run) ? run.map(String) : [String(run)];
}

const workflow = (name: string): Mapping =>
    mapping(
        parseYamlText(
            name,
            readFileSync(join(ROOT, ".github", "workflows", name), "utf8"),
        ),
    );
const stepsOf = (file: string, job: string): Mapping[] =>
    list(mapping(mapping(workflow(file)["jobs"])[job])["steps"]);

function sh(
    line: string,
    cwd: string,
    env: Record<string, string>,
    stand?: StandIns,
) {
    try {
        const stdout = execFileSync("sh", ["-c", line], {
            cwd,
            env: {
                ...(stand?.env ?? { PATH: process.env["PATH"] ?? "" }),
                ...env,
            },
            encoding: "utf8",
            stdio: ["ignore", "pipe", "pipe"],
        });
        return { status: 0, stderr: "", stdout: String(stdout) };
    } catch (error) {
        const failed = error as { status?: number; stderr?: string };
        return {
            status: failed.status ?? 1,
            stderr: failed.stderr ?? "",
            stdout: "",
        };
    }
}

// ---- theSecretsReachTheWorkerThroughAPrivateFile and anEmptySecretStopsTheDeployBeforeWrangler ----

const FULL = {
    R2_ACCOUNT_ID: "account",
    R2_PARENT_ACCESS_KEY_ID: "key-id",
    R2_PARENT_SECRET_ACCESS_KEY: "s3cr3t-value",
};
const RECORD_THE_FILE = `f="\${@: -1}"
stat -c '%a' "$f" > "$FAKE_DIR/mode"
cat "$f" > "$FAKE_DIR/content"
echo "$f" > "$FAKE_DIR/path"
`;
const DEPLOY = "worker:deploy-with-secrets";

/** Runs the line in a checkout with a stand-in of npx; the temporary folder is a folder of its own. */
function deploy(line: string, env: Record<string, string>) {
    const directory = scratch();
    const stand = new StandIns(directory);
    stand.add("npx", RECORD_THE_FILE);
    const checkout = join(directory, "checkout");
    const temporary = join(directory, "tmp");
    mkdirSync(checkout);
    mkdirSync(temporary);
    const result = sh(line, checkout, { TMPDIR: temporary, ...env }, stand);
    return { stand, directory, checkout, temporary, result };
}

/** The arguments wrangler received through npx, without the flag that keeps npx from downloading it (everyToolIsAdoptedAtAPinnedVersion). */
const wranglerArguments = (call: string): string =>
    call.replace(/^--no-install /, "");

/** What is wrong with the way the line hands the secrets to the Worker, or [] when nothing. */
function secretsFileFaults(line: string): string[] {
    const { stand, directory, checkout, temporary, result } = deploy(
        line,
        FULL,
    );
    const faults: string[] = [];
    if (
        result.status !== 0 ||
        !wranglerArguments(stand.calls("npx")[0] ?? "").startsWith(
            "wrangler deploy --secrets-file ",
        )
    )
        return ["the deploy tool is not called with a file of secrets"];
    if (readFileSync(join(directory, "mode"), "utf8").trim() !== "600")
        faults.push("the file is readable by others");
    const held = readFileSync(join(directory, "content"), "utf8");
    if (JSON.stringify(JSON.parse(held)) !== JSON.stringify(FULL))
        faults.push("the file does not hold the secrets");
    const path = readFileSync(join(directory, "path"), "utf8").trim();
    if (path.startsWith(checkout) || readdirSync(checkout).length > 0)
        faults.push("the file is inside the checkout");
    if (existsSync(path) || readdirSync(temporary).length > 0)
        faults.push("the file is not removed when the step ends");
    if (
        (result.stdout + result.stderr + stand.calls("npx").join("")).includes(
            "s3cr3t-value",
        )
    )
        faults.push("a secret is printed or passed as an argument");
    return faults;
}

const secretsLine = (): string => taskLines(DEPLOY).join("\n");

verifies(
    "theSecretsReachTheWorkerThroughAPrivateFile",
    () => {
        expect(secretsFileFaults(secretsLine())).toEqual([]);
    },
    () => {
        const open = secretsLine().replace(
            "npx --no-install wrangler",
            'chmod 644 "$f" && npx --no-install wrangler',
        );
        expect(secretsFileFaults(open)).toContain(
            "the file is readable by others",
        );
        const kept = secretsLine().replace(/trap '[^']*' EXIT && /, "");
        expect(secretsFileFaults(kept)).toContain(
            "the file is not removed when the step ends",
        );
        const inCheckout = secretsLine().replace(
            "f=$(mktemp)",
            "f=$PWD/secrets.json",
        );
        expect(secretsFileFaults(inCheckout)).toContain(
            "the file is inside the checkout",
        );
    },
);

verifies(
    "anEmptySecretStopsTheDeployBeforeWrangler",
    () => {
        for (const missing of Object.keys(FULL)) {
            for (const empty of ["", undefined]) {
                const env: Record<string, string> = { ...FULL };
                if (empty === undefined) delete env[missing];
                else env[missing] = empty;
                const { stand, temporary, result } = deploy(secretsLine(), env);
                expect(result.status, missing).not.toBe(0);
                expect(result.stderr).toContain(missing);
                expect(stand.calls("npx")).toEqual([]);
                expect(
                    readdirSync(temporary),
                    "no file is left behind",
                ).toEqual([]);
            }
        }
    },
    () => {
        const unguarded = secretsLine().replace(/^: .*? && f=/, "f=");
        expect(unguarded).not.toEqual(secretsLine());
        const { stand } = deploy(unguarded, { ...FULL, R2_ACCOUNT_ID: "" });
        expect(
            stand.calls("npx"),
            "an empty secret reaches the deploy",
        ).not.toEqual([]);
    },
);

// ---- theMigrationsAreAppliedBeforeTheCodeThatNeedsThem ----------------------------------------

/** Why the deploy of the status Worker could deploy code before its migrations, or after a failed one. */
function migrationFaults(steps: readonly Mapping[]): string[] {
    const runs = (step: Mapping, task: string): boolean =>
        String(step["run"] ?? "").includes(`//:${task}`);
    const migrate = steps.findIndex((s) => runs(s, "worker:apply-migrations"));
    const code = steps.findIndex((s) => runs(s, "worker:deploy"));
    const faults: string[] = [];
    if (migrate < 0) faults.push("the migrations are not applied");
    if (code < 0) faults.push("the code is not deployed");
    if (migrate >= 0 && code >= 0 && migrate > code)
        faults.push("the code is deployed before the migrations");
    const step = steps[migrate] ?? {};
    if (step["continue-on-error"] === true)
        faults.push("a failed migration does not stop the deploy");
    const after = steps[code] ?? {};
    if (
        after["if"] !== undefined &&
        /always\(\)|failure\(\)/.test(String(after["if"]))
    )
        faults.push("the deploy runs after a failed migration");
    return faults;
}

verifies(
    "theMigrationsAreAppliedBeforeTheCodeThatNeedsThem",
    () => {
        expect(migrationFaults(stepsOf("deploy-status.yml", "deploy"))).toEqual(
            [],
        );
        const stand = new StandIns(scratch());
        stand.add("npx");
        const lines = taskLines("worker:apply-migrations").join("\n");
        expect(sh(lines, scratch(), {}, stand).status).toBe(0);
        expect(stand.calls("npx").map(wranglerArguments)).toEqual([
            "wrangler d1 migrations apply status --remote",
        ]);
    },
    () => {
        const real = stepsOf("deploy-status.yml", "deploy");
        const reversed = real.toReversed();
        expect(migrationFaults(reversed)).toContain(
            "the code is deployed before the migrations",
        );
        const none = real.filter(
            (s) => !String(s["run"] ?? "").includes("apply-migrations"),
        );
        expect(migrationFaults(none)).toContain(
            "the migrations are not applied",
        );
    },
);

test("test_the_migrations_are_applied_before_the_code_that_needs_them_failed_migration_stops_the_deploy", () => {
    const real = stepsOf("deploy-status.yml", "deploy");
    expect(real.some((s) => s["continue-on-error"] === true)).toBe(false);
    const stand = new StandIns(scratch());
    stand.add("npx", "exit 1");
    const lines = taskLines("worker:apply-migrations").join("\n");
    expect(
        sh(lines, scratch(), {}, stand).status,
        "a failed migration is a failed step",
    ).not.toBe(0);
    const tolerated = real.map((s) =>
        String(s["run"] ?? "").includes("apply-migrations")
            ? { ...s, "continue-on-error": true }
            : s,
    );
    expect(migrationFaults(tolerated)).toContain(
        "a failed migration does not stop the deploy",
    );
});

// ---- aChangedHandoverIsReportedByTheLastCommit -------------------------------------------------

function git(directory: string, ...args: string[]): void {
    execFileSync(
        "git",
        [
            "-C",
            directory,
            "-c",
            "user.name=t",
            "-c",
            "user.email=t@e.test",
            "-c",
            "commit.gpgsign=false",
            ...args,
        ],
        { stdio: "ignore" },
    );
}

/** The output the line writes after a second commit that touches `path`. */
function reported(line: string, path: string): string {
    const repo = join(scratch(), "repo");
    mkdirSync(repo);
    git(repo, "init", "-q", "-b", "main");
    for (const folder of ["handovers", "apply", "token-permissions"]) {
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
    const output = join(scratch(), "output");
    writeFileSync(output, "");
    sh(line, repo, { GITHUB_OUTPUT: output });
    return readFileSync(output, "utf8");
}

const handoverLine = (): string =>
    taskLines("pipeline:detect-handover").join("\n");

verifies(
    "aChangedHandoverIsReportedByTheLastCommit",
    () => {
        expect(reported(handoverLine(), "secrets/handovers/a.yaml")).toBe(
            "changed=true\n",
        );
        expect(reported(handoverLine(), "secrets/apply/a.yaml")).toBe(
            "changed=true\n",
        );
        expect(
            reported(handoverLine(), "secrets/token-permissions/a.yaml"),
        ).toBe("changed=true\n");
        expect(reported(handoverLine(), "other.txt")).toBe("");
        expect(reported(handoverLine(), "secrets/other.yaml")).toBe("");
    },
    () => {
        const blind = handoverLine().replace(" secrets/apply", "");
        expect(blind).not.toEqual(handoverLine());
        expect(
            reported(blind, "secrets/apply/a.yaml"),
            "a report blind to the apply handovers",
        ).toBe("");
    },
);

// ---- theSummaryFlagIsTrueOnlyForANonEmptyFile --------------------------------------------------

function summaryFlag(line: string, content: string | null): string {
    const folder = scratch();
    mkdirSync(join(folder, ".cache", "pipeline"), { recursive: true });
    if (content !== null)
        writeFileSync(
            join(folder, ".cache", "pipeline", "summary.md"),
            content,
        );
    const output = join(folder, "output");
    writeFileSync(output, "");
    sh(line, folder, { GITHUB_OUTPUT: output, usage_mode: "found" });
    return readFileSync(output, "utf8");
}

const summaryLine = (): string => taskLines("pipeline:summarize").join("\n");

verifies(
    "theSummaryFlagIsTrueOnlyForANonEmptyFile",
    () => {
        expect(summaryFlag(summaryLine(), "a summary\n")).toBe("found=true\n");
        expect(summaryFlag(summaryLine(), "")).toBe("found=false\n");
        expect(summaryFlag(summaryLine(), null)).toBe("found=false\n");
    },
    () => {
        const exists = summaryLine().replace("[ -s ", "[ -e ");
        expect(exists).not.toEqual(summaryLine());
        expect(
            summaryFlag(exists, ""),
            "a test of existence reports an empty summary",
        ).toBe("found=true\n");
    },
);

// ---- thePublishStepLogsInByStdin ---------------------------------------------------------------

/** Why the publish workflow could put the registry token in an argument or copy before it signs in. */
function loginFaults(
    steps: readonly Mapping[],
    tasks: readonly string[],
): string[] {
    const faults: string[] = [];
    const login = steps.findIndex((s) =>
        String(s["uses"] ?? "").startsWith("docker/login-action@"),
    );
    const first = steps.findIndex((s) =>
        /release:(copy|sign)/.test(String(s["run"] ?? "")),
    );
    if (login < 0 || (first >= 0 && login > first))
        faults.push(
            "the registry login is not the action that reads the token itself, before the copy",
        );
    for (const step of steps) {
        const run = String(step["run"] ?? "");
        if (
            /\b(docker|skopeo|cosign) login\b|--password|--password-stdin|-p /.test(
                run,
            )
        )
            faults.push("a login is written in the step");
        if (mapping(step["env"])["TOKEN"] !== undefined)
            faults.push("the token is handed to a task as a variable");
    }
    for (const line of tasks)
        if (/login|TOKEN|password/.test(line))
            faults.push("a task line carries the token");
    return faults;
}

const publishJobs = ["copy", "attest"] as const;
const releaseTasks = (): string[] =>
    ["release:copy", "release:describe", "release:sign"].flatMap(taskLines);

verifies(
    "thePublishStepLogsInByStdin",
    () => {
        for (const job of publishJobs)
            expect(
                loginFaults(stepsOf("publish.yml", job), releaseTasks()),
                job,
            ).toEqual([]);
    },
    () => {
        const real = stepsOf("publish.yml", "copy");
        const noLogin = real.filter(
            (s) => !String(s["uses"] ?? "").startsWith("docker/login-action@"),
        );
        expect(loginFaults(noLogin, releaseTasks())).not.toEqual([]);
        const byArgument = [
            ...real,
            { run: "docker login ghcr.io --password $TOKEN" },
        ];
        expect(loginFaults(byArgument, releaseTasks())).toContain(
            "a login is written in the step",
        );
        expect(
            loginFaults(real, ['skopeo login --password "$TOKEN"']),
        ).toContain("a task line carries the token");
    },
);

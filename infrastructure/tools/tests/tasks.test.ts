// The tasks of the maintainer (secrets:set, bootstrap, adopt:draft, plan:show, code:test), run as
// functions against a context whose every program is a stand-in that records its call: a refusal
// that regresses shows as "the tool was called", and nothing real ever starts. The companion of
// each test runs the same case against a sabotaged implementation, one that does nothing, which is
// what a regression of a task would be: the case must then fail.
import { existsSync, mkdirSync, readdirSync } from "node:fs";
import { join } from "node:path";

import { expect, test } from "vitest";

import { adoptDraft } from "../src/adopt.ts";
import { bootstrap } from "../src/bootstrap.ts";
import { testUnits, unitsWithTests, type Tofu } from "../src/code-test.ts";
import { planShow } from "../src/plan-show.ts";
import { secretsSet, type Source } from "../src/secrets-set.ts";
import type { Runner } from "../src/stream.ts";
import { fake, type Fake, type FakeOptions } from "./pipeline/support.ts";

/** The names in a directory. */
const top = (directory: string): string[] => readdirSync(directory).toSorted();
const passing: Tofu = () => Promise.resolve({ status: 0, output: "" });
const failing: Tofu = () => Promise.resolve({ status: 1, output: "" });

const OPAQUE = "opaque-value-31b7";

interface Tasks {
    secretsSet: typeof secretsSet;
    bootstrap: typeof bootstrap;
    adoptDraft: typeof adoptDraft;
    planShow: typeof planShow;
    testUnits: typeof testUnits;
}
const real: Tasks = { secretsSet, bootstrap, adoptDraft, planShow, testUnits };
const nothing = (): Promise<number> => Promise.resolve(0);
/** What a regression of a task would be: every task does nothing. */
const sabotaged: Tasks = {
    secretsSet: nothing,
    bootstrap: nothing,
    adoptDraft: nothing,
    planShow: nothing,
    testUnits: nothing,
};

type Scenario = (tasks: Tasks) => void | Promise<void>;

/** The companion: the same case against a sabotaged implementation must fail. */
const mustFail = async (scenario: Scenario): Promise<void> => {
    await expect(
        Promise.resolve().then(() => scenario(sabotaged)),
    ).rejects.toThrow();
};

const valueOf = (value: string): Source => ({
    value: () => Promise.resolve(value),
});

// ---- secrets:set ----
function secrets(options: FakeOptions = {}): Fake {
    const stand = fake({
        ...options,
        respond: (call) => {
            if (call.program === "sops" && call.args[0] === "decrypt")
                return { stdout: '{"A":"1"}' };
            if (call.program === "sops")
                return { stdout: call.options.input ?? "" };
            return options.respond?.(call);
        },
    });
    stand.write("secrets/plan.enc.yaml", "original");
    mkdirSync(join(stand.root, "secrets", "apply"));
    return stand;
}

const a_secret_is_written_only_into_its_own_file: Scenario = async (tasks) => {
    const stand = secrets();
    expect(
        await tasks.secretsSet(
            stand.context,
            "NEW_TOKEN",
            false,
            valueOf(OPAQUE),
        ),
    ).toBe(0);
    const written = stand.read("secrets/plan.enc.yaml");
    expect(written, "the value joins the existing ones").toContain(OPAQUE);
    expect(written).toContain('"A"');
    expect(existsSync(join(stand.root, "secrets/plan.enc.yaml.new"))).toBe(
        false,
    );
    expect(
        [...stand.callsOf("sops"), ...stand.callsOf("gcloud")].join(""),
    ).not.toContain(OPAQUE);
    expect([...stand.printed, ...stand.errors].join("")).not.toContain(OPAQUE);
};
test("test_a_secret_is_written_only_into_its_own_file", () =>
    a_secret_is_written_only_into_its_own_file(real));
test("test_a_secret_is_written_only_into_its_own_file_detects_violation", () =>
    mustFail(a_secret_is_written_only_into_its_own_file));

const a_secret_is_written_only_into_its_own_file_apply_credential: Scenario =
    async (tasks) => {
        const stand = secrets();
        expect(
            await tasks.secretsSet(
                stand.context,
                "NEW_TOKEN",
                true,
                valueOf(OPAQUE),
            ),
        ).toBe(0);
        expect(stand.read("secrets/apply/NEW_TOKEN.enc.yaml")).toContain(
            OPAQUE,
        );
        expect(stand.read("secrets/plan.enc.yaml")).toBe("original");
    };
test("test_a_secret_is_written_only_into_its_own_file_apply_credential", () =>
    a_secret_is_written_only_into_its_own_file_apply_credential(real));
test("test_a_secret_is_written_only_into_its_own_file_apply_credential_detects_violation", () =>
    mustFail(a_secret_is_written_only_into_its_own_file_apply_credential));

const a_secret_is_written_only_into_its_own_file_name: Scenario = async (
    tasks,
) => {
    for (const name of ["lower", "1ABC", "A-B", "A B", "A;B"]) {
        const stand = secrets({
            env: { GOOGLE_OAUTH_ACCESS_TOKEN: undefined },
        });
        expect(
            await tasks.secretsSet(stand.context, name, false, valueOf(OPAQUE)),
        ).toBe(2);
        expect(stand.calls).toEqual([]);
    }
};
test("test_a_secret_is_written_only_into_its_own_file_name", () =>
    a_secret_is_written_only_into_its_own_file_name(real));
test("test_a_secret_is_written_only_into_its_own_file_name_detects_violation", () =>
    mustFail(a_secret_is_written_only_into_its_own_file_name));

const a_secret_is_written_only_into_its_own_file_empty_value: Scenario = async (
    tasks,
) => {
    // `$(cat)` of the shell dropped the trailing newlines, so a line feed alone is no value.
    for (const value of ["", "\n"]) {
        const stand = secrets();
        const code = await tasks.secretsSet(
            stand.context,
            "NEW_TOKEN",
            false,
            valueOf(value.replace(/\n+$/, "")),
        );
        expect(code).toBe(1);
        expect(stand.errors.join("\n")).toContain("nothing is written");
        expect(stand.read("secrets/plan.enc.yaml")).toBe("original");
        expect(
            readdirSync(join(stand.root, "secrets")).filter((f) =>
                f.endsWith(".new"),
            ),
        ).toEqual([]);
    }
};
test("test_a_secret_is_written_only_into_its_own_file_empty_value", () =>
    a_secret_is_written_only_into_its_own_file_empty_value(real));
test("test_a_secret_is_written_only_into_its_own_file_empty_value_detects_violation", () =>
    mustFail(a_secret_is_written_only_into_its_own_file_empty_value));

const a_secret_is_written_only_into_its_own_file_failed_encryption: Scenario =
    async (tasks) => {
        const stand = fake({
            respond: (call) =>
                call.program === "sops"
                    ? call.args[0] === "decrypt"
                        ? { stdout: "{}" }
                        : { status: 1 }
                    : undefined,
        });
        stand.write("secrets/plan.enc.yaml", "original");
        expect(
            await tasks.secretsSet(
                stand.context,
                "NEW_TOKEN",
                false,
                valueOf(OPAQUE),
            ),
        ).not.toBe(0);
        expect(stand.read("secrets/plan.enc.yaml")).toBe("original");
    };
test("test_a_secret_is_written_only_into_its_own_file_failed_encryption", () =>
    a_secret_is_written_only_into_its_own_file_failed_encryption(real));
test("test_a_secret_is_written_only_into_its_own_file_failed_encryption_detects_violation", () =>
    mustFail(a_secret_is_written_only_into_its_own_file_failed_encryption));

// ---- bootstrap ----
const terragrunt = (stand: Fake): string[] => stand.callsOf("terragrunt");
/** The runner of a test: it records the call as the context does and succeeds. */
const recording =
    (stand: Fake): Runner =>
    (_context, program, args) => {
        stand.calls.push({
            program,
            args,
            line: [program, ...args].join(" "),
            options: {},
            env: {},
        });
        return 0;
    };
function bootstrapped(env: Record<string, string> = {}): Fake {
    const stand = fake({
        env,
        respond: (call) =>
            call.program === "gcloud"
                ? { stdout: "access-token-from-gcloud\n" }
                : call.program === "gh"
                  ? { stdout: "gh-token\n" }
                  : undefined,
    });
    stand.write("bootstrap/terragrunt.hcl");
    return stand;
}

const the_bootstrap_runs_only_what_it_is_asked_for: Scenario = async (
    tasks,
) => {
    const stand = bootstrapped();
    expect(await tasks.bootstrap(stand.context, [], recording(stand))).toBe(2);
    expect(stand.errors.join("\n")).toContain("usage:");
    expect(terragrunt(stand)).toEqual([]);
};
test("test_the_bootstrap_runs_only_what_it_is_asked_for", () =>
    the_bootstrap_runs_only_what_it_is_asked_for(real));
test("test_the_bootstrap_runs_only_what_it_is_asked_for_detects_violation", () =>
    mustFail(the_bootstrap_runs_only_what_it_is_asked_for));

const the_bootstrap_runs_only_what_it_is_asked_for_plan_file: Scenario = async (
    tasks,
) => {
    const stand = bootstrapped();
    const plan = `${stand.root}/.cache/plans/bootstrap.tfplan`;
    expect(
        await tasks.bootstrap(stand.context, ["plan"], recording(stand)),
    ).toBe(0);
    expect(
        await tasks.bootstrap(stand.context, ["apply"], recording(stand)),
    ).toBe(0);
    expect(terragrunt(stand)).toEqual([
        `terragrunt run -- plan -input=false -out=${plan}`,
        `terragrunt run -- apply -input=false ${plan}`,
    ]);
};
test("test_the_bootstrap_runs_only_what_it_is_asked_for_plan_file", () =>
    the_bootstrap_runs_only_what_it_is_asked_for_plan_file(real));
test("test_the_bootstrap_runs_only_what_it_is_asked_for_plan_file_detects_violation", () =>
    mustFail(the_bootstrap_runs_only_what_it_is_asked_for_plan_file));

const the_bootstrap_runs_only_what_it_is_asked_for_local_state: Scenario =
    async (tasks) => {
        const calls: string[] = [];
        for (const state of [undefined, "1", "0"]) {
            const stand = bootstrapped(
                state === undefined ? {} : { BOOTSTRAP_LOCAL_STATE: state },
            );
            await tasks.bootstrap(stand.context, ["plan"], recording(stand));
            calls.push(...terragrunt(stand));
        }
        const [plain = "", local = "", other = ""] = calls;
        expect(plain).not.toContain("--feature");
        expect(local).toContain("--feature local_state=true");
        expect(other).not.toContain("--feature");
    };
test("test_the_bootstrap_runs_only_what_it_is_asked_for_local_state", () =>
    the_bootstrap_runs_only_what_it_is_asked_for_local_state(real));
test("test_the_bootstrap_runs_only_what_it_is_asked_for_local_state_detects_violation", () =>
    mustFail(the_bootstrap_runs_only_what_it_is_asked_for_local_state));

const the_bootstrap_runs_only_what_it_is_asked_for_argument: Scenario = async (
    tasks,
) => {
    const stand = bootstrapped();
    expect(
        await tasks.bootstrap(
            stand.context,
            ["state", "list"],
            recording(stand),
        ),
    ).toBe(0);
    expect(terragrunt(stand)).toEqual(["terragrunt run -- state list"]);
    expect([...stand.printed, ...stand.errors].join("")).not.toContain(
        "gh-token",
    );
};
test("test_the_bootstrap_runs_only_what_it_is_asked_for_argument", () =>
    the_bootstrap_runs_only_what_it_is_asked_for_argument(real));
test("test_the_bootstrap_runs_only_what_it_is_asked_for_argument_detects_violation", () =>
    mustFail(the_bootstrap_runs_only_what_it_is_asked_for_argument));

// ---- adopt:draft ----
const a_draft_and_a_downloaded_run_stay_in_the_cache_kind: Scenario = async (
    tasks,
) => {
    for (const kind of [
        "google_project",
        "cloudflare",
        "cloudflare_",
        "cloudflare_X",
        "cloudflare_a;b",
    ]) {
        const stand = fake();
        expect(
            await tasks.adoptDraft(stand.context, { kind, account: false }),
        ).toBe(2);
        expect([...stand.callsOf("tofu"), ...stand.callsOf("sops")]).toEqual(
            [],
        );
        expect(existsSync(join(stand.root, ".cache", "draft"))).toBe(false);
    }
};
test("test_a_draft_and_a_downloaded_run_stay_in_the_cache_kind", () =>
    a_draft_and_a_downloaded_run_stay_in_the_cache_kind(real));
test("test_a_draft_and_a_downloaded_run_stay_in_the_cache_kind_detects_violation", () =>
    mustFail(a_draft_and_a_downloaded_run_stay_in_the_cache_kind));

const a_draft_and_a_downloaded_run_stay_in_the_cache: Scenario = async (
    tasks,
) => {
    const stand = fake({
        respond: (call) =>
            call.program === "cf-terraforming"
                ? { stdout: 'resource "cloudflare_zone" "a" {}\n' }
                : undefined,
    });
    expect(
        await tasks.adoptDraft(stand.context, {
            kind: "cloudflare_zone",
            zone: "z1",
            account: false,
        }),
    ).toBe(0);
    expect(stand.printed.join("\n")).toContain("1 resources");
    expect(top(stand.root)).toEqual([".cache"]);
    expect(
        existsSync(
            join(stand.root, ".cache", "draft", "cloudflare_zone.z1.tf"),
        ),
    ).toBe(true);
    expect(stand.callsOf("cf-terraforming")[0]).toContain("--zone z1");
};
test("test_a_draft_and_a_downloaded_run_stay_in_the_cache", () =>
    a_draft_and_a_downloaded_run_stay_in_the_cache(real));
test("test_a_draft_and_a_downloaded_run_stay_in_the_cache_detects_violation", () =>
    mustFail(a_draft_and_a_downloaded_run_stay_in_the_cache));

// ---- plan:show ----
const a_draft_and_a_downloaded_run_stay_in_the_cache_run_id: Scenario = async (
    tasks,
) => {
    for (const run of ["abc", "12a", "../x", "1 2"]) {
        const stand = fake();
        expect(await tasks.planShow(stand.context, run, () => 0)).not.toBe(0);
        expect(stand.callsOf("gh")).toEqual([]);
    }
};
test("test_a_draft_and_a_downloaded_run_stay_in_the_cache_run_id", () =>
    a_draft_and_a_downloaded_run_stay_in_the_cache_run_id(real));
test("test_a_draft_and_a_downloaded_run_stay_in_the_cache_run_id_detects_violation", () =>
    mustFail(a_draft_and_a_downloaded_run_stay_in_the_cache_run_id));

const a_draft_and_a_downloaded_run_stay_in_the_cache_run: Scenario = async (
    tasks,
) => {
    const stand = fake({
        respond: (call) => {
            if (call.program === "gh")
                mkdirSync(String(call.args[4]), { recursive: true });
            return undefined;
        },
    });
    expect(await tasks.planShow(stand.context, "42", () => 0)).toBe(0);
    expect(stand.callsOf("gh")).toEqual([
        `gh run download 42 --dir ${stand.root}/.cache/shown/42`,
    ]);
};
test("test_a_draft_and_a_downloaded_run_stay_in_the_cache_run", () =>
    a_draft_and_a_downloaded_run_stay_in_the_cache_run(real));
test("test_a_draft_and_a_downloaded_run_stay_in_the_cache_run_detects_violation", () =>
    mustFail(a_draft_and_a_downloaded_run_stay_in_the_cache_run));

// ---- code:test ----
function tftestTree(units: string[]): Fake {
    const stand = fake();
    for (const unit of units) stand.write(`${unit}/tests/x.tftest.hcl`);
    return stand;
}

const code_test_tests_every_directory_that_holds_a_tftest_file: Scenario =
    async (tasks) => {
        const stand = tftestTree(["good", "bad", "nested/inner"]);
        stand.write("untested/main.tf");
        stand.write(".cache/tofu/old/tests/y.tftest.hcl");
        const tested: string[] = [];
        const tofu: Tofu = (unit, args) => {
            if (args[0] === "test") tested.push(unit);
            return Promise.resolve(
                unit === "bad" && args[0] === "test"
                    ? { status: 1, output: "failing\n" }
                    : { status: 0, output: "" },
            );
        };
        const printed: string[] = [];
        const code = await tasks.testUnits(
            unitsWithTests(stand.root),
            tofu,
            (text) => printed.push(text),
        );
        expect(code).not.toBe(0);
        expect(tested.toSorted()).toEqual(["bad", "good", "nested/inner"]);
        expect(printed.join("")).toContain("failing");
    };
test("test_code_test_tests_every_directory_that_holds_a_tftest_file", () =>
    code_test_tests_every_directory_that_holds_a_tftest_file(real));
test("test_code_test_tests_every_directory_that_holds_a_tftest_file_detects_violation", () =>
    mustFail(code_test_tests_every_directory_that_holds_a_tftest_file));

test("test_code_test_tests_every_directory_that_holds_a_tftest_file_passes", async () => {
    const stand = tftestTree(["good"]);
    expect(
        await testUnits(unitsWithTests(stand.root), passing, () => undefined),
    ).toBe(0);
});

test("test_code_test_tests_every_directory_that_holds_a_tftest_file_passes_detects_violation", async () => {
    const stand = tftestTree(["good"]);
    expect(
        await testUnits(unitsWithTests(stand.root), failing, () => undefined),
    ).toBe(1);
});

test("the plugin cache is written by one init at a time, whatever the number of units", async () => {
    let running = 0;
    let most = 0;
    const tofu: Tofu = async (_unit, args) => {
        if (args[0] === "init") {
            running += 1;
            most = Math.max(most, running);
            await new Promise((resolve) => setTimeout(resolve, 5));
            running -= 1;
        }
        return { status: 0, output: "" };
    };
    expect(
        await testUnits(["a", "b", "c", "d"], tofu, () => undefined, 4),
    ).toBe(0);
    expect(most).toBe(1);
});

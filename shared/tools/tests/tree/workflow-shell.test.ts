// What was the shell of a workflow step and is now a typed command or a line of a generated workflow:
// the one required check, the key of a cache, the smoke test and the rollback. The shape of a workflow is
// read from the generated file. Each companion hands the check a wrong input.
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { expect, test } from "vitest";

import { parseYamlText } from "../../../core/src/index.ts";
import { verifies } from "../../../core/src/testing.ts";
import {
    smoke,
    type Ask,
    type Reply,
    type WorkerName,
} from "../../../../.github/tools/src/worker.ts";
import { MONOREPO } from "../helpers/model.ts";
import { pair } from "../helpers/pair.ts";

const WORKFLOWS = join(MONOREPO, ".github", "workflows");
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

// ---- every cache key a workflow asks for is not empty --------------------------------------

/** The value of the line `NAME = "value"` of a file, or "" when it has none: what `hashFiles` of the cache key hashes. */
function valueOf(text: string, name: string): string {
    const line = text
        .split("\n")
        .find((l) => l.trimStart().startsWith(`${name} =`));
    return line?.split("=")[1]?.trim().replaceAll('"', "") ?? "";
}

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

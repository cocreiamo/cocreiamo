// The plan runs for a change a plan reads and says why it did not for any other.
import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";

import { planScope, readsAPlan, scope } from "../../src/pipeline/scope.ts";
import { fake, variant } from "./support.ts";

const REPOSITORY = "cocreiamo/cocreiamo";

variant(
    "test_a_plan_runs_only_for_a_change_a_plan_reads",
    () => {
        const read = (changed: string[]) =>
            planScope({
                event: "pull_request",
                repository: REPOSITORY,
                headRepository: REPOSITORY,
                changed,
            });
        expect(read(["infrastructure/dns/terragrunt.hcl"]).run).toBe(true);
        expect(read([".github/workflows/plan.yml"]).run).toBe(true);
        expect(read([".github/actions/install-tools/action.yml"]).run).toBe(
            true,
        );
        expect(
            read([
                "README.md",
                "infrastructure/docs/a.md",
                "infrastructure/x.md",
            ]).run,
        ).toBe(false);
        for (const file of [
            "infrastructure/skills/a/SKILL.md",
            "infrastructure/model/a.sysml",
            "infrastructure/requirements/a.sysml",
            "infrastructure/tests/a.hcl",
            "infrastructure/configured-by-hand.yaml",
            "infrastructure/deadlines.yaml",
            "www/index.html",
        ])
            expect(readsAPlan(file), file).toBe(false);
        expect(
            planScope({
                event: "merge_group",
                repository: REPOSITORY,
                changed: undefined,
            }),
            "when it cannot tell what changed, it plans",
        ).toMatchObject({ run: true });
        expect(
            planScope({
                event: "pull_request",
                repository: REPOSITORY,
                headRepository: REPOSITORY,
                changed: [],
            }).reason,
        ).toContain("no units changed");
    },
    () => {
        expect(
            planScope({
                event: "pull_request",
                repository: REPOSITORY,
                headRepository: "someone/fork",
                changed: ["infrastructure/dns/terragrunt.hcl"],
            }),
            "a fork gets no plan and no token",
        ).toMatchObject({ run: false });
        expect(
            planScope({
                event: "push",
                repository: REPOSITORY,
                changed: ["infrastructure/dns/terragrunt.hcl"],
            }).run,
            "a push is planned by the apply workflow",
        ).toBe(false);
        expect(readsAPlan("infrastructure/dns/terragrunt.hcl")).toBe(true);
    },
);

variant(
    "test_a_plan_runs_only_for_a_change_a_plan_reads_the_command",
    async () => {
        const f = fake({
            env: {
                EVENT: "pull_request",
                REPOSITORY,
                HEAD_REPOSITORY: REPOSITORY,
                BASE: "abc",
            },
            respond: (call) =>
                call.program === "git"
                    ? {
                          stdout: "infrastructure/dns/terragrunt.hcl\nREADME.md\n",
                      }
                    : undefined,
        });
        const output = join(f.root, "github-output");
        writeFileSync(output, "");
        f.context.env["GITHUB_OUTPUT"] = output;
        expect(await scope(f.context)).toBe(0);
        expect(readFileSync(output, "utf8")).toBe("run=true\n");
        expect(f.callsOf("git")[0]).toContain("diff --name-only abc HEAD");
        expect(f.printed.join()).toContain("a plan of the units");
    },
    async () => {
        const f = fake({
            env: {
                EVENT: "pull_request",
                REPOSITORY,
                HEAD_REPOSITORY: REPOSITORY,
                BASE: "abc",
            },
            respond: (call) =>
                call.program === "git" ? { stdout: "README.md\n" } : undefined,
        });
        const output = join(f.root, "github-output");
        writeFileSync(output, "");
        f.context.env["GITHUB_OUTPUT"] = output;
        await scope(f.context);
        expect(readFileSync(output, "utf8")).toBe("run=false\n");
        expect(existsSync(output)).toBe(true);
        const failing = fake({
            env: { EVENT: "merge_group", REPOSITORY, BASE: "abc" },
            respond: (call) =>
                call.program === "git" ? { status: 128 } : undefined,
        });
        const target = join(failing.root, "out");
        writeFileSync(target, "");
        failing.context.env["GITHUB_OUTPUT"] = target;
        await scope(failing.context);
        expect(
            readFileSync(target, "utf8"),
            "a git that fails leaves the plan to run",
        ).toBe("run=true\n");
    },
);

// The pipeline run for real on throwaway trees: OpenTofu and Terragrunt, with the key service replaced by a
// stand-in that "decrypts" to nothing and "encrypts" by wrapping, so that a log never stays in clear. Nothing
// here signs in anywhere. The tools come from the pins of infrastructure/mise.toml, through `mise exec`.
import { commandRunner } from "../../../../shared/core/src/process.ts";
import {
    chmodSync,
    existsSync,
    mkdirSync,
    mkdtempSync,
    readdirSync,
    readFileSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

import { expect } from "vitest";

import { apply } from "../../src/pipeline/apply.ts";
import { environmentOf, realContext } from "../../src/pipeline/context.ts";
import { plan } from "../../src/pipeline/plan.ts";
import { planSummary } from "../../src/pipeline/summary.ts";
import { variant } from "../pipeline/support.ts";

const infrastructure = resolve(import.meta.dirname, "../../..");
const MARKER = "marker-4c1e77-never-public";
const MARKED_PLAN = "marker-7f3a9c-never-public";

/** Runs a program and returns its output; throws when it fails. */
function succeed(
    program: string,
    args: readonly string[],
    options: Parameters<typeof commandRunner.run>[2] = {},
): string {
    const result = commandRunner.run(program, args, options);
    if (result.status !== 0)
        throw new Error(
            `${program} ${args.join(" ")} failed: ${result.stderr}`,
        );
    return result.stdout;
}

/** The PATH the pinned tools of the folder give. */
const toolPath = (): string =>
    succeed("mise", [
        "exec",
        "-C",
        infrastructure,
        "--",
        "printenv",
        "PATH",
    ]).trim();

const tofu = (directory: string, ...args: string[]): string =>
    succeed("mise", [
        "exec",
        "-C",
        infrastructure,
        "--",
        "tofu",
        `-chdir=${directory}`,
        ...args,
    ]);

function throwaway(): { root: string; env: Record<string, string> } {
    const base = mkdtempSync(join(tmpdir(), "pipeline-machine-"));
    const root = join(base, "tree");
    mkdirSync(join(root, "secrets"), { recursive: true });
    writeFileSync(join(root, "secrets", "plan.enc.yaml"), "{}\n");
    writeFileSync(
        join(root, "root.hcl"),
        'terraform {\n  source = "${get_terragrunt_dir()}//."\n}\n' +
            'generate "backend" {\n  path      = "backend.tf"\n  if_exists = "overwrite"\n' +
            '  contents  = "terraform {\\n  backend \\"local\\" {\\n    path = \\"${get_repo_root()}/.state/${path_relative_to_include()}.tfstate\\"\\n  }\\n}\\n"\n}\n',
    );
    for (const unit of ["first", "second", "by-hand"]) {
        mkdirSync(join(root, unit));
        let text =
            'include "root" {\n  path = find_in_parent_folders("root.hcl")\n}\n';
        if (unit === "by-hand")
            text += 'exclude {\n  if      = true\n  actions = ["all"]\n}\n';
        writeFileSync(join(root, unit, "terragrunt.hcl"), text);
        writeFileSync(
            join(root, unit, "main.tf"),
            `resource "terraform_data" "thing" {\n  input = "${MARKER}-${unit}"\n}\n`,
        );
    }
    writeFileSync(join(root, ".gitignore"), ".state/\n.cache/\n");
    const git = [
        "-c",
        "user.email=t@example.org",
        "-c",
        "user.name=t",
        "-c",
        "commit.gpgsign=false",
    ];
    succeed("git", ["init", "-q", "-b", "main", root]);
    succeed("git", [...git, "add", "-A"], { cwd: root });
    succeed("git", [...git, "commit", "-q", "-m", "init"], { cwd: root });

    const bin = join(base, "bin");
    mkdirSync(bin);
    writeFileSync(
        join(bin, "sops"),
        `#!/usr/bin/env node\nconst a = process.argv[2];\nif (a === "decrypt") console.log("{}");\nelse if (a === "encrypt") console.log('{"sealed": true}');\nelse process.exit(1);\n`,
    );
    chmodSync(join(bin, "sops"), 0o755);
    return {
        root,
        env: {
            PATH: `${bin}:${toolPath()}`,
            GOOGLE_OAUTH_ACCESS_TOKEN: "none",
            TG_DOWNLOAD_DIR: join(root, ".cache", "terragrunt"),
        },
    };
}

function contextOf(root: string, env: Record<string, string>) {
    const printed: string[] = [];
    const errors: string[] = [];
    const context = {
        ...realContext(root, root),
        out: (l: string) => printed.push(l),
        err: (l: string) => errors.push(l),
    };
    for (const name of [
        "GITHUB_OUTPUT",
        "GITHUB_EVENT_NAME",
        "GOOGLE_APPLICATION_CREDENTIALS",
    ])
        delete context.env[name];
    Object.assign(context.env, env);
    return { context, printed, errors };
}

variant(
    "test_pipeline_tasks_plan_and_apply",
    async () => {
        const { root, env } = throwaway();
        const out = join(root, ".cache", "pipeline");
        const planned = contextOf(root, env);
        expect(await plan(planned.context, [])).toBe(0);
        const publicText = [...planned.printed, ...planned.errors].join("\n");
        expect(publicText).toContain("first: succeeded");
        expect(publicText).toContain("second: succeeded");
        expect(publicText).toContain("by-hand: excluded");
        // Nothing OpenTofu printed is public, and no log stays in clear.
        expect(publicText).not.toContain(MARKER);
        const summary = readFileSync(join(out, "summary.md"), "utf8");
        expect(summary).not.toContain(MARKER);
        expect(summary).toContain("**first**: 1 to create");
        expect(summary).toContain("- `terraform_data.thing`: create");
        expect(
            readFileSync(join(out, "artifact", "units"), "utf8")
                .split(/\s+/)
                .filter(Boolean),
        ).toEqual(["first", "second"]);
        expect(
            readdirSync(join(out, "log")).filter((n) => n.endsWith(".log")),
        ).toEqual([]);
        expect(
            JSON.parse(
                readFileSync(
                    join(out, "artifact", "plan.log.enc.json"),
                    "utf8",
                ),
            ),
        ).toEqual({ sealed: true });

        const applied = contextOf(root, env);
        expect(await apply(applied.context)).toBe(0);
        expect(
            [...applied.printed, ...applied.errors].join("\n"),
        ).not.toContain(MARKER);
        expect(readdirSync(join(root, ".state")).toSorted()).toEqual([
            "first.tfstate",
            "second.tfstate",
        ]);

        // What was applied is no longer a difference, and the unit that excludes itself was never touched.
        const again = contextOf(root, env);
        expect(await plan(again.context, [])).toBe(0);
        expect(readFileSync(join(out, "artifact", "units"), "utf8")).toBe("");
        expect(readFileSync(join(out, "summary.md"), "utf8")).toContain(
            "**first**: no change",
        );
    },
    async () => {
        // A unit that fails fails the task, and still shows no value.
        const { root, env } = throwaway();
        writeFileSync(
            join(root, "first", "main.tf"),
            `resource "x" {\n  # ${MARKER}\n`,
        );
        const planned = contextOf(root, env);
        expect(await plan(planned.context, [])).not.toBe(0);
        const text = [...planned.printed, ...planned.errors].join("\n");
        expect(text).toContain("first: failed");
        expect(text).not.toContain(MARKER);
        expect(
            readFileSync(join(root, ".cache/pipeline/summary.md"), "utf8"),
        ).toContain("**first**: the plan failed");

        // The apply task refuses what is not a unit.
        mkdirSync(join(root, ".cache/pipeline/artifact"), { recursive: true });
        writeFileSync(
            join(root, ".cache/pipeline/artifact/units"),
            "../outside\n",
        );
        const applied = contextOf(root, env);
        expect(await apply(applied.context)).not.toBe(0);
        expect(applied.errors.join()).toContain("refused");
    },
);

variant(
    "test_no_resource_value_in_public",
    () => {
        const directory = mkdtempSync(join(tmpdir(), "marked-plan-"));
        writeFileSync(
            join(directory, "main.tf"),
            `resource "terraform_data" "created" {\n  input = "${MARKED_PLAN}"\n}\noutput "shown" {\n  value = "${MARKED_PLAN}"\n}\noutput "hidden" {\n  value     = "${MARKED_PLAN}"\n  sensitive = true\n}\n`,
        );
        tofu(directory, "init", "-input=false");
        tofu(directory, "plan", "-input=false", "-out=plan");
        const real = JSON.parse(tofu(directory, "show", "-json", "plan")) as {
            resource_changes: {
                address: string;
                change: { actions: string[]; importing?: unknown };
            }[];
        };
        expect(JSON.stringify(real)).toContain(MARKED_PLAN); // the plan does carry the marker
        // An adopted resource: the identifier it is adopted by is not public either.
        const adopted = structuredClone(
            real.resource_changes[0] ?? {
                address: "",
                change: { actions: [] },
            },
        );
        adopted.address = "terraform_data.adopted";
        adopted.change.actions = ["no-op"];
        adopted.change.importing = { id: MARKED_PLAN };
        real.resource_changes.push(adopted);
        const text = planSummary("example", real);
        expect(text).not.toContain(MARKED_PLAN);
        expect(text).toContain("- `terraform_data.created`: create");
        expect(text).toContain("- `terraform_data.adopted`: import");
        expect(text).toContain("- `output.hidden`: create");
        expect(text.startsWith("**example**: 3 to create, 1 to import")).toBe(
            true,
        );
    },
    () => {
        // A summary that passes a value on is seen: the marker is in what it prints.
        const leaking = planSummary("example", {
            resource_changes: [
                { address: MARKED_PLAN, change: { actions: ["create"] } },
            ],
        });
        expect(leaking).toContain(MARKED_PLAN);
        expect(existsSync(infrastructure)).toBe(true);
    },
);

/**
 * A throwaway tree as a fresh checkout has it, with no .cache, and an OpenTofu that refuses a plugin cache
 * folder that does not exist, as the real one does when it installs a provider (observed on a hosted runner:
 * "The specified plugin cache dir ... cannot be opened"). The units here need no provider, so the stand-in
 * says it before handing over to the real OpenTofu.
 */
function freshCheckout(): { root: string; env: Record<string, string> } {
    const tree = throwaway();
    const bin = join(tree.root, "..", "bin");
    const real = succeed("mise", [
        "which",
        "-C",
        infrastructure,
        "tofu",
    ]).trim();
    writeFileSync(
        join(bin, "tofu"),
        `#!/usr/bin/env node\nconst { existsSync } = require("node:fs");\nconst { spawnSync } = require("node:child_process");\nconst cache = process.env.TF_PLUGIN_CACHE_DIR;\nif (cache && !existsSync(cache)) {\n  console.error("The specified plugin cache dir " + cache + " cannot be opened");\n  process.exit(1);\n}\nprocess.exit(spawnSync(${JSON.stringify(real)}, process.argv.slice(2), { stdio: "inherit" }).status ?? 1);\n`,
    );
    chmodSync(join(bin, "tofu"), 0o755);
    const cache = join(tree.root, ".cache", "plugins");
    expect(existsSync(join(tree.root, ".cache"))).toBe(false);
    return {
        root: tree.root,
        env: { ...tree.env, TF_PLUGIN_CACHE_DIR: cache },
    };
}

variant(
    "test_a_fresh_checkout_plans",
    async () => {
        const { root, env } = freshCheckout();
        const planned = contextOf(root, env);
        expect(await plan(planned.context, []), planned.errors.join("\n")).toBe(
            0,
        );
        expect(existsSync(env["TF_PLUGIN_CACHE_DIR"] ?? "")).toBe(true);
    },
    async () => {
        // A context that starts programs without preparing the folders they need: the refusal of the runner.
        const { root, env } = freshCheckout();
        const planned = contextOf(root, env);
        const bare = {
            ...planned.context,
            exec: (
                program: string,
                args: readonly string[],
                options: {
                    cwd?: string;
                    env?: Readonly<Record<string, string>>;
                } = {},
            ) => {
                const result = commandRunner.run(program, [...args], {
                    cwd: options.cwd ?? root,
                    env: environmentOf(planned.context, options.env),
                    maxBuffer: 256 * 1024 * 1024,
                });
                return {
                    status: result.status ?? 1,
                    stdout: result.stdout,
                    stderr: result.stderr,
                };
            },
        };
        expect(await plan(bare, [])).not.toBe(0);
        expect(existsSync(env["TF_PLUGIN_CACHE_DIR"] ?? "")).toBe(false);
    },
);

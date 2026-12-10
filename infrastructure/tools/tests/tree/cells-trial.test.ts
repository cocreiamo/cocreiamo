// The trial of the migration to cells (ADR-0022), on a throwaway tree of units made of
// `terraform_data` and a local state: no provider, no credential, nothing reaches a platform.
// It answers what the design assumed and could not read: which units a change selects, which
// action a `removed` block has in a plan, and whether a failed cell stops the others. What it
// cannot answer is anything about a real provider; that is tried on the first cell the pipeline
// applies, which the founder approves.
import { commandRunner } from "../../../../shared/core/src/process.ts";
import {
    mkdirSync,
    mkdtempSync,
    readFileSync,
    existsSync,
    rmSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";

import { afterAll, expect, test } from "vitest";

const ROOT_HCL =
    'generate "backend" {\n  path      = "backend.tf"\n  if_exists = "overwrite"\n' +
    '  contents  = "terraform {\\n  backend \\"local\\" {\\n    path = \\"${get_parent_terragrunt_dir()}' +
    '/state/${path_relative_to_include()}.tfstate\\"\\n  }\\n}\\n"\n}\n';
const UNIT =
    'include "root" {\n  path = find_in_parent_folders("root.hcl")\n}\n';
const CELL = `${UNIT}terraform {\n  source = "\${get_parent_terragrunt_dir()}/modules//m"\n}\n`;
const resource = (value: string): string =>
    `resource "terraform_data" "x" {\n  input = "${value}"\n}\n`;
const FORGET =
    "removed {\n  from = terraform_data.x\n  lifecycle {\n    destroy = false\n  }\n}\n";
const FAILING =
    'resource "terraform_data" "z" {\n  input = "v"\n  lifecycle {\n    precondition {\n' +
    '      condition     = false\n      error_message = "refused"\n    }\n  }\n}\n';

const trees: string[] = [];
afterAll(() => {
    for (const tree of trees) rmSync(tree, { recursive: true, force: true });
});

// OpenTofu and Terragrunt are pinned by infrastructure/mise.toml, not by the root: the root typed check runs
// this file too, so the two are installed from the lock and the child gets the folder's environment.
const INFRASTRUCTURE = resolve(import.meta.dirname, "../../..");
let folderEnvironment: NodeJS.ProcessEnv | undefined;
function infrastructureEnvironment(): NodeJS.ProcessEnv {
    if (folderEnvironment !== undefined) return folderEnvironment;
    const mise = (args: string[]) => {
        const result = commandRunner.run("mise", [
            "-C",
            INFRASTRUCTURE,
            ...args,
        ]);
        if (result.status !== 0)
            throw new Error(`mise ${args.join(" ")} failed: ${result.stderr}`);
        return result.stdout;
    };
    mise(["install", "opentofu", "terragrunt"]);
    folderEnvironment = {
        ...process.env,
        ...(JSON.parse(mise(["env", "--json"])) as Record<string, string>),
    };
    return folderEnvironment;
}

function run(
    command: string,
    args: string[],
    cwd: string,
): { status: number; stdout: string } {
    const result = commandRunner.run(command, args, {
        cwd,
        stdio: ["ignore", "pipe", "pipe"],
        ...(command === "terragrunt"
            ? { env: infrastructureEnvironment() }
            : {}),
    });
    return result.status === 0 && result.error === undefined
        ? { status: 0, stdout: result.stdout }
        : { status: result.status ?? 1, stdout: result.stdout };
}

function write(path: string, text: string): void {
    mkdirSync(dirname(path), { recursive: true });
    writeFileSync(path, text);
}

function commit(tree: string, message: string): void {
    run("git", ["add", "-A"], tree);
    run(
        "git",
        [
            "-c",
            "user.email=t@example.org",
            "-c",
            "user.name=t",
            "-c",
            "commit.gpgsign=false",
            "commit",
            "-qm",
            message,
        ],
        tree,
    );
}

function fresh(name: string): string {
    const tree = mkdtempSync(join(tmpdir(), `${name}-`));
    trees.push(tree);
    return tree;
}

function throwaway(): string {
    const tree = fresh("cells");
    write(join(tree, "root.hcl"), ROOT_HCL);
    write(join(tree, "modules/m/main.tf"), resource("m1"));
    for (const cell of ["a", "b", "c"])
        write(join(tree, `cells/${cell}/terragrunt.hcl`), CELL);
    run("git", ["init", "-q", "."], tree);
    commit(tree, "one");
    return tree;
}

const selected = (tree: string): string[] =>
    run("terragrunt", ["find", "--filter", "[HEAD~1...HEAD]"], tree)
        .stdout.split("\n")
        .map((line) => line.trim())
        .filter(Boolean)
        .toSorted();

test("test_a_change_to_one_tenant_plans_only_its_cell", () => {
    const tree = throwaway();
    write(join(tree, "cells/b/inputs.yaml"), "changed: true\n");
    commit(tree, "two");
    expect(
        selected(tree),
        "the inputs of one cell select that cell alone",
    ).toEqual(["cells/b"]);
});

test("test_a_change_to_the_template_plans_every_cell", () => {
    const tree = throwaway();
    write(join(tree, "modules/m/main.tf"), resource("m2"));
    commit(tree, "two");
    expect(
        selected(tree),
        "a change of the module of the cells is a change of every cell",
    ).toEqual(["cells/a", "cells/b", "cells/c"]);
});

test("test_a_change_to_one_tenant_plans_only_its_cell_detects_violation", () => {
    const tree = throwaway();
    write(join(tree, "modules/m/main.tf"), resource("m2"));
    commit(tree, "two");
    expect(selected(tree)).not.toEqual(["cells/b"]);
});

test("test_a_change_to_the_template_plans_every_cell_detects_violation", () => {
    const tree = throwaway();
    write(join(tree, "cells/c/inputs.yaml"), "changed: true\n");
    commit(tree, "two");
    expect(selected(tree)).not.toEqual(["cells/a", "cells/b", "cells/c"]);
});

function oldUnits(): string {
    const tree = fresh("old");
    write(join(tree, "root.hcl"), ROOT_HCL);
    for (const unit of ["e", "f"]) {
        write(join(tree, `old/${unit}/terragrunt.hcl`), UNIT);
        write(join(tree, `old/${unit}/main.tf`), resource("v"));
    }
    run(
        "terragrunt",
        [
            "run",
            "--all",
            "--non-interactive",
            "--",
            "apply",
            "-auto-approve",
            "-input=false",
        ],
        tree,
    );
    return tree;
}

const planAll = (tree: string) =>
    run(
        "terragrunt",
        [
            "run",
            "--all",
            "--non-interactive",
            "--out-dir",
            join(tree, "plans"),
            "--json-out-dir",
            join(tree, "json"),
            "--",
            "plan",
            "-input=false",
            "-lock=false",
        ],
        tree,
    );

const actions = (tree: string, unit: string): string[][] =>
    (
        JSON.parse(
            readFileSync(join(tree, `json/old/${unit}/tfplan.json`), "utf8"),
        ) as {
            resource_changes: { change: { actions: string[] } }[];
        }
    ).resource_changes.map((change) => change.change.actions);

test("test_a_migration_step_destroys_nothing", () => {
    const tree = oldUnits();
    for (const unit of ["e", "f"])
        write(join(tree, `old/${unit}/main.tf`), FORGET);
    planAll(tree);
    expect(
        actions(tree, "e"),
        "a removed block that does not destroy is a forget, and nothing is deleted",
    ).toEqual([["forget"]]);
});

test("test_a_migration_step_destroys_nothing_detects_violation", () => {
    const tree = oldUnits();
    write(
        join(tree, "old/e/main.tf"),
        "removed {\n  from = terraform_data.x\n  lifecycle {\n    destroy = true\n  }\n}\n",
    );
    write(join(tree, "old/f/main.tf"), FORGET);
    planAll(tree);
    expect(
        actions(tree, "e"),
        "a removed block that says destroy is the one that deletes",
    ).toEqual([["delete"]]);
});

test("test_a_failed_cell_does_not_stop_the_others", () => {
    const tree = oldUnits();
    write(join(tree, "old/e/main.tf"), FORGET);
    write(join(tree, "old/f/main.tf"), FORGET);
    write(join(tree, "old/f/z.tf"), FAILING);
    const result = planAll(tree);
    expect(result.status, "a failed unit fails the run").not.toBe(0);
    expect(actions(tree, "e"), "the unit that did not fail is planned").toEqual(
        [["forget"]],
    );
    expect(existsSync(join(tree, "json/old/f/tfplan.json"))).toBe(false);
});

test("test_a_failed_cell_does_not_stop_the_others_detects_violation", () => {
    const tree = oldUnits();
    write(join(tree, "old/e/main.tf"), FORGET);
    write(join(tree, "old/f/main.tf"), FORGET);
    expect(planAll(tree).status).toBe(0);
});

// The merge drivers of the generated files and the lock files: the contract with the generator's output
// list, the wiring of the setup, and a merge in a temporary repository that ends without a conflict and
// with the files written again by their owning tools.
import { commandRunner, run } from "../../../core/src/process.ts";
import { generatedPaths } from "../../../core/src/generate.ts";
import { miseTasks, parseTomlText } from "../../../core/src/index.ts";
import { readFileSync, rmSync } from "node:fs";
import { join, resolve } from "node:path";
import { afterEach, describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";

import { GENERATED_DIRECTORIES } from "../../src/lib/generate-claude.ts";
import {
    ATTRIBUTE,
    DRIVER,
    GROUPS,
    type Outputs,
    block,
    entries,
    folderPatternFaults,
    regenerate,
    setup,
    trackedBeside,
    withBlock,
} from "../../src/lib/merge-drivers.ts";
import { git, scratch, scratchRepo, write } from "../helpers/scratch-repo.ts";

const root = resolve(import.meta.dirname, "../../../..");
const bin = join(root, "shared/tools/src/bin/merge-drivers.ts");
const outputs = () => {
    const files = generatedPaths(root);
    return {
        files,
        folders: GENERATED_DIRECTORIES,
        tracked: trackedBeside(commandRunner, root, files),
    };
};
const made: string[] = [];
afterEach(() => {
    for (const path of made.splice(0))
        rmSync(path, { recursive: true, force: true });
});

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

function tracked(): string[] {
    return succeed("git", ["ls-files", "-z"], {
        cwd: root,
        maxBuffer: 1 << 28,
    })
        .split("\0")
        .filter((path) => path !== "");
}

function attributeOf(
    files: string[],
    name: string,
    cwd = root,
): Map<string, string> {
    const text = succeed("git", ["check-attr", "-z", name, "--stdin"], {
        cwd,
        input: `${files.join("\0")}\0`,
        maxBuffer: 1 << 28,
    });
    const fields = text.split("\0");
    const found = new Map<string, string>();
    for (let index = 0; index + 2 < fields.length; index += 3)
        found.set(fields[index] ?? "", fields[index + 2] ?? "");
    return found;
}

const folderOutputs: Outputs = {
    files: ["gen/a.ts", "gen/b.ts", "mixed/c.json"],
    folders: [],
    tracked: [
        "gen/a.ts",
        "gen/b.ts",
        "gen/hand.ts",
        "mixed/c.json",
        "mixed/d.md",
    ],
};

fitness("theMergeAttributesOfGeneratedFilesNameTheirFolders", {
    check: ({ text, outputs: given }: { text: string; outputs: Outputs }) =>
        folderPatternFaults(text, given),
    conforming: {
        text: readFileSync(join(root, ".gitattributes"), "utf8"),
        outputs: outputs(),
    },
    violating: {
        input: {
            text: [
                "/gen/a.ts merge=regenerate regenerate=generated linguist-generated",
                "/gen/b.ts merge=regenerate regenerate=generated linguist-generated",
                "/mixed/c.json merge=regenerate regenerate=generated linguist-generated",
            ].join("\n"),
            outputs: folderOutputs,
        },
        violations: [
            "gen/a.ts is named alone; gen/ holds more generated files than written ones, so its pattern is gen/*",
            "gen/b.ts is named alone; gen/ holds more generated files than written ones, so its pattern is gen/*",
        ],
    },
});

describe("the attributes of the generated files by folder", () => {
    test("a folder of generated files is one pattern and its written file an exception", () => {
        expect(block(folderOutputs).split("\n").slice(1, -2).slice(-3)).toEqual(
            [
                "/gen/* merge=regenerate regenerate=generated linguist-generated",
                "/gen/hand.ts -merge -regenerate -linguist-generated",
                "/mixed/c.json merge=regenerate regenerate=generated linguist-generated",
            ],
        );
    });
});

describe("the attributes of the generated files and the lock files", () => {
    test("the generated block of .gitattributes is what the output list of the generator writes", () => {
        const text = readFileSync(join(root, ".gitattributes"), "utf8");
        expect(withBlock(text, block(outputs()))).toBe(text);
    });

    test("every generated output and every lock file has the merge driver, and no other file has it", () => {
        const files = tracked();
        const merge = attributeOf(files, "merge");
        const withDriver = files.filter((file) => merge.get(file) === DRIVER);
        const generated = new Set([...generatedPaths(root), ".gitattributes"]);
        const folders = GENERATED_DIRECTORIES.map((folder) => `${folder}/`);
        const wanted = files.filter(
            (file) =>
                generated.has(file) ||
                folders.some((folder) => file.startsWith(folder)) ||
                (/(^|\/)(mise\.lock|package-lock\.json|pnpm-lock\.yaml|MODULE\.bazel\.lock)$/.test(
                    file,
                ) &&
                    !file.startsWith("third_party/")) ||
                file.startsWith(".mise/locks/") ||
                file === ".claude/settings.json",
        );
        expect(withDriver.toSorted()).toEqual(wanted.toSorted());
        for (const path of generatedPaths(root)) expect(files).toContain(path);
    });

    test("every file with the driver names the tool that writes it again", () => {
        const files = tracked();
        const merge = attributeOf(files, "merge");
        const group = attributeOf(files, ATTRIBUTE);
        const known = new Set(GROUPS.map((entry) => entry.name));
        for (const file of files.filter((name) => merge.get(name) === DRIVER))
            expect(known.has(group.get(file) ?? "")).toBe(true);
        expect(entries(outputs()).length).toBeGreaterThan(10);
    });
});

describe("the setup", () => {
    test("is a dependency of the install and runs after every mise install", () => {
        const toml = {
            ...(parseTomlText(
                "mise.toml",
                readFileSync(join(root, "mise.toml"), "utf8"),
            ) as { hooks: { postinstall: string } }),
            tasks: miseTasks(root) as Record<
                string,
                { depends?: string[]; run?: string | string[] }
            >,
        };
        expect(toml.hooks.postinstall).toBe("mise run git:setup");
        expect(toml.tasks["typed:install"]?.depends).toContain("git:setup");
        expect(
            readFileSync(join(root, "shared/lefthook.yml"), "utf8"),
        ).toContain("mise run git:regenerate");
        expect(String(toml.tasks["git:setup"]?.run)).toContain(
            "merge-drivers.ts",
        );
    });

    test("writes the driver into the configuration of a fresh clone, with no package installed", () => {
        const clone = scratch();
        made.push(clone);
        succeed("git", ["init", "-q", clone], { stdio: "pipe" });
        expect(
            run("git", ["config", "--get", `merge.${DRIVER}.driver`], {
                cwd: clone,
            }).status,
        ).toBe(1);
        succeed(process.execPath, [bin, "setup", "--root", clone], {
            stdio: "pipe",
        });
        expect(
            run("git", ["config", "--get", `merge.${DRIVER}.driver`], {
                cwd: clone,
            }).stdout.trim(),
        ).toBe("true");
    });
});

describe("a merge of a generated file and a lock file", () => {
    function repository(): string {
        const path = scratchRepo();
        made.push(path);
        write(
            path,
            ".gitattributes",
            withBlock(
                "* text=auto\n",
                block({ files: ["generated.txt"], folders: [], tracked: [] }),
            ),
        );
        write(path, "mise.lock", "pins of the base\n");
        write(path, "generated.txt", "base\n");
        write(path, "source.txt", "base\n");
        git(path, "add", "-A");
        git(path, "commit", "-q", "-m", "base");
        git(path, "checkout", "-q", "-b", "other");
        write(path, "mise.lock", "pins of the other branch\n");
        write(path, "generated.txt", "written from the other source\n");
        write(path, "source.txt", "other\n");
        git(path, "commit", "-q", "-am", "other");
        git(path, "checkout", "-q", "main");
        write(path, "mise.lock", "pins of main\n");
        write(path, "generated.txt", "written from the source of main\n");
        git(path, "commit", "-q", "-am", "main");
        return path;
    }

    // The tools of the table, as scripts of the temporary repository: what each writes depends on the merged sources.
    const tools = new Map([
        [
            "mise-lock",
            [["sh", "-c", 'echo "pins for $(cat source.txt)" > mise.lock']],
        ],
        [
            "generated",
            [
                [
                    "sh",
                    "-c",
                    'echo "written from $(cat source.txt)" > generated.txt',
                ],
            ],
        ],
    ]);

    test("without the driver it conflicts, on both files", () => {
        const path = repository();
        const merged = run(
            "git",
            [
                "-c",
                "user.name=t",
                "-c",
                "user.email=t@e.test",
                "merge",
                "--no-edit",
                "other",
            ],
            { cwd: path },
        );
        expect(merged.status).not.toBe(0);
        expect(readFileSync(join(path, "mise.lock"), "utf8")).toContain(
            "<<<<<<<",
        );
    });

    test("with the driver the merge succeeds and the owning tools write both files again", () => {
        const path = repository();
        setup(commandRunner, path);
        const identity = [
            "-c",
            "user.name=t",
            "-c",
            "user.email=t@e.test",
            "-c",
            "commit.gpgsign=false",
        ];
        const merged = run(
            "git",
            [...identity, "merge", "--no-edit", "other"],
            { cwd: path },
        );
        expect(merged.status, merged.stderr + merged.stdout).toBe(0);
        // The merge went on with our side, as the driver keeps it.
        expect(readFileSync(join(path, "mise.lock"), "utf8")).toBe(
            "pins of main\n",
        );

        const wroteAgain = regenerateIn(path, identity, tools);
        expect(wroteAgain).toEqual(["mise-lock", "generated"]);
        expect(readFileSync(join(path, "mise.lock"), "utf8")).toBe(
            "pins for other\n",
        );
        expect(readFileSync(join(path, "generated.txt"), "utf8")).toBe(
            "written from other\n",
        );
        expect(
            run("git", ["status", "--porcelain"], { cwd: path }).stdout,
        ).toBe("");
        const parents = run(
            "git",
            ["rev-list", "--parents", "-n", "1", "HEAD"],
            { cwd: path },
        )
            .stdout.trim()
            .split(" ");
        expect(parents).toHaveLength(3);
        expect(
            run("git", ["show", "--stat", "--format=", "HEAD"], { cwd: path })
                .stdout,
        ).toContain("generated.txt");
    });

    test("a fast-forward and a file only one side changed write nothing again", () => {
        const path = repository();
        expect(regenerateIn(path, [], tools)).toEqual([]);
    });
});

/** `regenerate` with the identity of the test, since the amend of the merge commit needs one. */
function regenerateIn(
    path: string,
    identity: string[],
    tools: ReadonlyMap<string, readonly (readonly string[])[]>,
): string[] {
    const runner = {
        run: (program: string, args: readonly string[] = [], options = {}) =>
            run(
                program,
                program === "git" ? [...identity, ...args] : args,
                options,
            ),
    };
    return regenerate(runner, path, tools);
}

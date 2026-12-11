// The consistency of the Bazel files with the npm packages of the monorepo, as functions of the texts
// (tests/tree/bazel-consistency.test.ts feeds them the tree). Three rules:
//   1. every folder with a package.json has a BUILD.bazel with its test (the macro `node_package` given its
//      Vitest, which declares `npm_test`, or a target of that name);
//   2. every label a BUILD.bazel names resolves: its package has a BUILD.bazel, and the target is a name
//      defined there (literally or by a macro of shared/bazel) or a file of the package;
//   3. every package.json of a workspace is a `data` of `npm.npm_translate_lock` in MODULE.bazel, or the
//      lock is not rebuilt when it changes.
import { existsSync, readFileSync } from "node:fs";
import { dirname, join } from "node:path";

/** The names a macro of shared/bazel declares in the package that calls it. */
export const MACRO_TARGETS: Readonly<Record<string, readonly string[]>> = {
    node_package: ["node_modules"],
    node_tests: [],
    component: ["files", "component", "tests"],
};

const withoutComments = (text: string): string =>
    text
        .split("\n")
        .map((line) => line.replace(/(^|\s)#.*$/, ""))
        .join("\n");

/** The targets a BUILD.bazel text defines: `name = "x"` and what its macro calls declare. */
export function definedTargets(build: string): Set<string> {
    const text = withoutComments(build);
    const names = new Set(
        [...text.matchAll(/\bname\s*=\s*"([^"]+)"/g)].map((m) => m[1] ?? ""),
    );
    // A target named by the loop variable of a comprehension: the first string of each tuple it walks.
    if (/\bfor\s+\w+(\s*,\s*\w+)*\s+in\b/.test(text))
        for (const m of text.matchAll(/\(\s*"([a-z0-9_]+)"\s*,/g))
            names.add(m[1] ?? "");
    for (const [macro, declared] of Object.entries(MACRO_TARGETS))
        if (new RegExp(`\\b${macro}\\(`).test(text))
            for (const name of declared) names.add(name);
    // node_package declares the Vitest run only when it is given the Vitest of its workspace.
    if (/\bnode_package\([^)]*\bvitest_test\s*=/.test(text))
        for (const name of ["npm_test", "npm_test_files"]) names.add(name);
    return names;
}

/** The labels a BUILD.bazel names that can be resolved here: `//pkg:target`, `//pkg` and `:target`; patterns and external labels are left out. */
export function labelsIn(build: string): string[] {
    return [
        ...withoutComments(build).matchAll(
            /"((?:\/\/[^":*@"\s]*)?:?[^":*@"\s]*)"/g,
        ),
    ]
        .map((m) => m[1] ?? "")
        .filter(
            (label) =>
                label.startsWith("//") ||
                (label.startsWith(":") && label.length > 1),
        );
}

const placeOf = (pkg: string): string => (pkg === "" ? "." : pkg);

/** The npm packages the package.json of `pkg` depends on; none when it has no package.json. */
function dependenciesOf(root: string, pkg: string): Set<string> {
    const file = join(root, pkg, "package.json");
    if (!existsSync(file)) return new Set();
    const manifest = JSON.parse(readFileSync(file, "utf8")) as Record<
        string,
        unknown
    >;
    return new Set(
        ["dependencies", "devDependencies", "optionalDependencies"].flatMap(
            (field) => {
                const deps = manifest[field];
                return typeof deps === "object" && deps !== null
                    ? Object.keys(deps)
                    : [];
            },
        ),
    );
}

/** Why `label`, written in the package `from` (a folder relative to `root`), names nothing; undefined when it resolves. */
export function unresolved(
    root: string,
    from: string,
    label: string,
): string | undefined {
    let pkg = from;
    let target: string;
    if (label.startsWith("//")) {
        const [path = "", name] = label.slice(2).split(":");
        if (path === "visibility") return undefined;
        pkg = path;
        // `//pkg` alone names the package: a component lists its dependencies so.
        target = name ?? "";
    } else target = label.slice(1);
    // `:__pkg__` and `:__subpackages__` are visibilities, not targets.
    if (target.startsWith("__")) return undefined;
    const buildFile = join(root, pkg, "BUILD.bazel");
    if (!existsSync(buildFile))
        return `${label}: no BUILD.bazel in ${placeOf(pkg)}`;
    if (target === "" || existsSync(join(root, pkg, target))) return undefined;
    // `__pkg__` and `__subpackages__` are the package specifications of a visibility, not targets.
    if (target === "__pkg__" || target === "__subpackages__") return undefined;
    const defined = definedTargets(readFileSync(buildFile, "utf8"));
    if (defined.has(target)) return undefined;
    // npm_link_all_packages(name = "node_modules") declares one link per dependency of the package.json.
    const linked = /^node_modules\/(.+)$/.exec(target)?.[1];
    if (
        linked !== undefined &&
        defined.has("node_modules") &&
        dependenciesOf(root, pkg).has(linked)
    )
        return undefined;
    return `${label}: no target or file ${target} in ${placeOf(pkg)}`;
}

/** The faults of rule 2 for one BUILD.bazel. */
export function labelFaults(
    root: string,
    from: string,
    build: string,
): string[] {
    return [...new Set(labelsIn(build))]
        .map((label) => unresolved(root, from, label))
        .filter((fault): fault is string => fault !== undefined)
        .map((fault) => `${join(from, "BUILD.bazel")}: ${fault}`);
}

/** The faults of rule 1 for one folder with a package.json; `build` is its BUILD.bazel text, or undefined when it has none. */
export function testFaults(
    folder: string,
    build: string | undefined,
): string[] {
    if (build === undefined)
        return [`${folder}: has a package.json and no BUILD.bazel`];
    return definedTargets(build).has("npm_test")
        ? []
        : [
              `${folder}/BUILD.bazel: no target npm_test; call node_package (shared/bazel/node.bzl)`,
          ];
}

/** The folders whose package.json the translation of the lock reads, from MODULE.bazel. */
export function translatedPackages(module: string): Set<string> {
    const block = /npm_translate_lock\(([\s\S]*?)\n\)/.exec(module)?.[1] ?? "";
    return new Set(
        [...block.matchAll(/"\/\/([^":]*):package\.json"/g)].map(
            (m) => m[1] ?? "",
        ),
    );
}

/** The faults of rule 3: a folder of the workspace whose package.json is not listed. */
export function translationFaults(
    folders: readonly string[],
    module: string,
): string[] {
    const listed = translatedPackages(module);
    return folders
        .filter((folder) => !listed.has(folder))
        .map(
            (folder) =>
                `MODULE.bazel: npm_translate_lock data does not list //${folder}:package.json`,
        );
}

/** The folders of the workspace, from the `packages:` list of pnpm-workspace.yaml. */
export function workspaceFolders(pnpmWorkspace: string): string[] {
    const block =
        /^packages:\n((?:\s+- .*\n?)+)/m.exec(pnpmWorkspace)?.[1] ?? "";
    return [...block.matchAll(/- (\S+)/g)].map((m) => m[1] ?? "");
}

export const parentOf = (path: string): string =>
    dirname(path) === "." ? "" : dirname(path);

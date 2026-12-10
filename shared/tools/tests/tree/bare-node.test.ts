// A tool or a test starts Node as `process.execPath`, never as the bare name `node`. Under a Bazel
// `js_binary` the bare name is the launcher script of rules_js, which stands first on the PATH of every
// child and starts the node it was given; a child that starts `node` through it can start itself again,
// without end. The path of the running Node is the one program that cannot be that script.
import { commandRunner } from "../../../core/src/process.ts";
import { readFileSync } from "node:fs";
import { join } from "node:path";

import { expect, test } from "vitest";

import { MONOREPO } from "../helpers/model.ts";

/** The places that start a program named `node`: a call of the process functions, a list that begins with it, or a command string that does. */
const BARE_NODE = [
    /\b(?:spawn|spawnSync|execFile|execFileSync|fork)\(\s*["'`]node["'`]/,
    /\b(?:exec|execSync)\(\s*["'`]node\s/,
    /\[\s*["'`]node["'`]\s*,/,
    /\b(?:stream|run|capture)\(\s*["'`]node["'`]/,
];

export function bareNodeFaults(file: string, text: string): string[] {
    return text
        .split("\n")
        .flatMap((line, index) =>
            BARE_NODE.some((pattern) => pattern.test(line))
                ? [`${file}:${String(index + 1)}: ${line.trim()}`]
                : [],
        )
        .concat(
            /\b(?:spawn|spawnSync|execFile|execFileSync|stream)\(\s*\n\s*["'`]node["'`]\s*,/.test(
                text,
            )
                ? [`${file}: a call with the program \`node\` on the next line`]
                : [],
        );
}

const SOURCES = (): string[] => {
    const listed = commandRunner.run("git", [
        "-C",
        MONOREPO,
        "ls-files",
        "*.ts",
        "*.mts",
    ]);
    if (listed.status !== 0)
        throw new Error(`git -C ${MONOREPO} ls-files failed: ${listed.stderr}`);
    return listed.stdout
        .split("\n")
        .filter((f) => f !== "" && !f.startsWith("third_party/"))
        .filter((f) => f !== "shared/tools/tests/tree/bare-node.test.ts");
};

test("no TypeScript file starts a program named node", () => {
    const sources = SOURCES();
    expect(sources.length, "the root is wrong").toBeGreaterThan(100);
    expect(
        sources.flatMap((file) =>
            bareNodeFaults(file, readFileSync(join(MONOREPO, file), "utf8")),
        ),
    ).toEqual([]);
});

test("a call that starts node by its bare name is found (the companion)", () => {
    expect(
        bareNodeFaults("a.ts", 'spawnSync("node", [bin]);').length,
    ).toBeGreaterThan(0);
    expect(
        bareNodeFaults("a.ts", 'stand.run(["node", bin, "x"]);').length,
    ).toBeGreaterThan(0);
    expect(
        bareNodeFaults("a.ts", 'execSync("node tool.ts");').length,
    ).toBeGreaterThan(0);
    expect(
        bareNodeFaults("a.ts", 'execFileSync(\n    "node",\n    [x],\n);')
            .length,
    ).toBeGreaterThan(0);
    expect(
        bareNodeFaults("a.ts", "spawnSync(process.execPath, [bin]);"),
    ).toEqual([]);
});

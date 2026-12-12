// `node toml-check.ts`, run in the folder to check: `taplo fmt --check`, and the names of the files it
// refuses. taplo 0.10.0 writes its error lines to an asynchronous error output it never flushes and then
// exits, so on a loaded machine the line that names the file is lost; its exit status never is. So the
// verdict is taplo's, and on a failure each file is asked about on its own: the names come from exit
// statuses too. taplo keeps the choice of the files (it accepts an excluded one).
import { globSync } from "node:fs";

import { commandRunner } from "../../../core/src/process.ts";

// The second pattern: `*` does not match a name that starts with a dot.
const PATTERNS = ["**/*.toml", "**/.*.toml"];
// Never ours, and large: they are not walked at all.
const NOT_WALKED = ["**/node_modules", "third_party", "bazel-*"];

function taplo(files: readonly string[]): { status: number; stderr: string } {
    const result = commandRunner.run("taplo", ["fmt", "--check", ...files]);
    if (result.error !== undefined) throw result.error;
    return { status: result.status ?? 1, stderr: result.stderr };
}

const whole = taplo([]);
if (whole.status !== 0) {
    process.stderr.write(whole.stderr);
    for (const file of globSync(PATTERNS, { exclude: NOT_WALKED }).toSorted())
        if (taplo([file]).status !== 0)
            console.error(`toml: ${file} is not properly formatted`);
    console.error(
        "toml: `taplo fmt --check` failed; `mise run format` writes the corrections",
    );
    process.exitCode = whole.status;
}

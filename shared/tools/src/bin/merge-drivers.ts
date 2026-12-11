// The merge drivers of the generated files and the lock files:
//   merge-drivers.ts setup [--root DIR]               writes `merge.regenerate.*` into the git configuration
//   merge-drivers.ts regenerate [--root DIR]          after a merge: writes again what a driver kept our side of
//   merge-drivers.ts attributes write|check [--root DIR]   the generated block of .gitattributes
import { readFileSync, writeFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/command.ts";
import { commandRunner } from "../../../core/src/process.ts";
import {
    block,
    regenerate,
    setup,
    withBlock,
    trackedBeside,
} from "../lib/merge-drivers.ts";

await main(async () => {
    const { values, positionals } = parseArgs({
        options: { root: { type: "string" } },
        allowPositionals: true,
    });
    const [action, mode] = positionals;
    const root = resolve(values.root ?? ".");
    if (action === "setup") {
        setup(commandRunner, root);
    } else if (action === "regenerate") {
        const groups = regenerate(commandRunner, root);
        if (groups.length > 0)
            console.log(`regenerated after the merge: ${groups.join(", ")}`);
    } else if (
        action === "attributes" &&
        (mode === "write" || mode === "check")
    ) {
        // Loaded here only: `setup` and `regenerate` run before the packages are installed.
        const { generatedPaths } =
            await import("../../../core/src/generate.ts");
        const { GENERATED_DIRECTORIES } =
            await import("../lib/generate-claude.ts");
        const files = generatedPaths(root);
        const wanted = block({
            files,
            folders: GENERATED_DIRECTORIES,
            tracked: trackedBeside(commandRunner, root, files),
        });
        const file = join(root, ".gitattributes");
        const text = readFileSync(file, "utf8");
        const next = withBlock(text, wanted);
        if (mode === "write") {
            if (next !== text) writeFileSync(file, next);
        } else if (next !== text) {
            throw new Error(
                ".gitattributes: its generated block differs from the generator's output list; run `mise run generate`, never edit it",
            );
        }
    } else {
        throw new Error(
            "usage: merge-drivers.ts setup|regenerate|attributes write|check [--root DIR]",
        );
    }
});

// Imports nothing of the core: the Bazel target of this tool carries only the pilot readers.
// sysml-check: the test of a model, run by the Bazel test `model_check` (shared/bazel/sysml.bzl).
import { parseArgs } from "node:util";

import { checkModel } from "../lib/sysml-check.ts";

try {
    const { values, positionals } = parseArgs({
        allowPositionals: true,
        options: {
            shell: { type: "string" },
            library: { type: "string" },
            out: { type: "string" },
        },
    });
    if (
        values.shell === undefined ||
        values.library === undefined ||
        positionals.length === 0
    )
        throw new Error(
            "usage: sysml-check.ts --shell <pilot shell> --library <library.tar> <model files>",
        );
    process.exitCode = checkModel(
        values.shell,
        values.library,
        positionals,
        values.out,
    );
} catch (error) {
    console.error(error instanceof Error ? error.message : String(error));
    process.exitCode = 1;
}

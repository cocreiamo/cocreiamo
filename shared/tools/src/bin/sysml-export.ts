// Imports nothing of the core: the Bazel target of this tool carries only the pilot readers.
// sysml-export: exports a model to JSON, run by the Bazel rule `model_export` (shared/bazel/sysml.bzl).
import { parseArgs } from "node:util";

import { exportModel } from "../lib/sysml-export.ts";

try {
    const { values, positionals } = parseArgs({
        allowPositionals: true,
        options: {
            exporter: { type: "string" },
            library: { type: "string" },
            out: { type: "string" },
        },
    });
    if (
        values.exporter === undefined ||
        values.library === undefined ||
        values.out === undefined ||
        positionals.length === 0
    )
        throw new Error(
            "usage: sysml-export.ts --exporter <to_json> --library <library.tar> --out <file> <source>=<path>...",
        );
    process.exitCode = exportModel(
        values.exporter,
        values.library,
        values.out,
        positionals,
    );
} catch (error) {
    console.error(error instanceof Error ? error.message : String(error));
    process.exitCode = 1;
}

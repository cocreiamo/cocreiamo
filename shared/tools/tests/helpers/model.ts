// The model of the requirements/ directory, exported once per process: the export Bazel hands a test
// as data (under `bazel test`, the runfiles), or one bazelisk call that builds it (under mise).
import type { SpawnSyncReturns } from "node:child_process";
import { spawnSync } from "../../../core/src/process.ts";
import { existsSync } from "node:fs";
import { join, resolve } from "node:path";

import { exportModel, type Model } from "../../../core/src/sysml.ts";

/** The folder `shared/`. */
export const ROOT = resolve(import.meta.dirname, "../../..");
/** The monorepo. */
export const MONOREPO = resolve(ROOT, "..");

/** The export Bazel hands a test as data, or null outside Bazel. */
export function prebuiltExport(): string | null {
    const runfiles = process.env["TEST_SRCDIR"];
    if (!runfiles) return null;
    const path = join(
        runfiles,
        process.env["TEST_WORKSPACE"] ?? "_main",
        "shared",
        "model_export.json",
    );
    if (!existsSync(path))
        throw new Error(
            `the test must list //shared:model_export in its data: ${path}`,
        );
    return path;
}

let cached: Model | undefined;
let built: SpawnSyncReturns<string> | null = null;

/** The elements of the requirements/ directory. Outside Bazel it builds the model check and the export with one bazelisk call, cached by the content of the files. */
export function model(): Model {
    if (cached !== undefined) return cached;
    const exported = prebuiltExport();
    if (exported === null)
        built = spawnSync(
            "bazelisk",
            [
                "test",
                "--noshow_progress",
                "--keep_going",
                "//shared:model_check",
                "//shared:model_export",
            ],
            {
                cwd: MONOREPO,
                encoding: "utf8",
            },
        );
    cached = exportModel(null, { root: ROOT, build: false, exported });
    return cached;
}

/** What the one bazelisk call that validated and exported the model returned; null under Bazel, where the export comes as data. */
export function modelBuild(): SpawnSyncReturns<string> | null {
    model();
    return built;
}

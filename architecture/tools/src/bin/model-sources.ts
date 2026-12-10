// `mise run model:check` (the sources of every requirement) and `mise run model:matrix`.
import { readdirSync } from "node:fs";
import { join, resolve } from "node:path";

import { capture, main } from "../../../../shared/core/src/index.ts";
import { marks, matrixText, modelFaults } from "../model-sources.ts";
import { readModel, sources } from "../sysml.ts";

await main(() => {
    const root = resolve(process.cwd());
    const top = capture("git", ["rev-parse", "--show-toplevel"], {
        cwd: root,
    }).trim();
    capture(
        "bazelisk",
        [
            "build",
            "--noshow_progress",
            "--ui_event_filters=-info",
            "//architecture:model_export",
        ],
        { cwd: top },
    );
    const model = readModel(
        join(top, "bazel-bin", "architecture", "model_export.json"),
    );
    if (process.argv[2] === "matrix") {
        console.log(
            matrixText(
                sources(model),
                marks(model, "Applicability"),
                marks(model, "Example"),
            ),
        );
        return;
    }
    const decisions = new Set(
        readdirSync(join(top, "architecture", "decisions"))
            .filter((name) => name.endsWith(".md"))
            .map((name) => name.slice(0, -3)),
    );
    const faults = modelFaults(model, decisions);
    if (faults.length > 0)
        throw new Error(faults.map((f) => `model:check: ${f}`).join("\n"));
});

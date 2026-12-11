// `mise run setup:install` and `setup:check`: setup_tool.py install|check [--project DIR]
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import {
    ADAPTER,
    adapterCommand,
    claudeDrift,
    installClaude,
    projectDirectory,
    readSettings,
    runLefthook,
    SETTINGS,
    SHARED,
    sparseDrift,
    sparsePathsFor,
    topLevelDirectories,
} from "../lib/setup-tool.ts";

await main(() => {
    const { values, positionals } = parseArgs({
        options: { project: { type: "string" } },
        allowPositionals: true,
    });
    const [action, ...extra] = positionals;
    if ((action !== "install" && action !== "check") || extra.length > 0)
        throw new Error("usage: setup-tool.ts install|check [--project DIR]");
    const project =
        values.project === undefined
            ? projectDirectory()
            : resolve(values.project);
    if (action === "install") {
        if (runLefthook(project, "install") !== 0) {
            process.exitCode = 1;
            return;
        }
        console.log(
            `git hooks installed; Claude Code entry: ${installClaude(project)}`,
        );
        return;
    }
    const settings = readSettings(resolve(project, SETTINGS));
    const faults = [
        ...claudeDrift(
            settings,
            adapterCommand(project),
            resolve(SHARED, ADAPTER),
        ),
        ...sparseDrift(settings, sparsePathsFor(topLevelDirectories(project))),
    ];
    if (runLefthook(project, "check-install") !== 0)
        faults.push(
            "the git hooks are not installed or no longer match lefthook.yml",
        );
    for (const fault of faults)
        console.error(`setup:check: ${fault}; run mise run setup`);
    if (faults.length > 0) process.exitCode = 1;
});

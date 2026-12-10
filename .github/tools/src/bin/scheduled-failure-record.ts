// `mise run //:scheduled-failure:record`: writes the record of a failed scheduled run and names its branch
// (GH_TOKEN, GITHUB_REPOSITORY, GITHUB_RUN_ID, GITHUB_WORKFLOW, GITHUB_SERVER_URL, DEFAULT_BRANCH).
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";

import { main, requireEnv } from "../../../../shared/core/src/index.ts";

import { outputLine, writeOutputs } from "../output.ts";
import { ghSource, report } from "../scheduled-failure.ts";

await main(() => {
    const env = requireEnv([
        "GITHUB_REPOSITORY",
        "GITHUB_RUN_ID",
        "GITHUB_WORKFLOW",
        "GITHUB_SERVER_URL",
    ] as const);
    const root = process.env["MISE_PROJECT_ROOT"] ?? process.cwd();
    const base = process.env["DEFAULT_BRANCH"] ?? "main";
    const found = report(
        ghSource(env.GITHUB_REPOSITORY, env.GITHUB_RUN_ID, base, root),
        {
            workflow: env.GITHUB_WORKFLOW,
            run: `${env.GITHUB_SERVER_URL}/${env.GITHUB_REPOSITORY}/actions/runs/${env.GITHUB_RUN_ID}`,
            now: new Date(),
        },
    );
    const file = join(root, found.record);
    mkdirSync(dirname(file), { recursive: true });
    writeFileSync(file, found.text);
    writeOutputs(
        outputLine("branch", found.branch) +
            outputLine("record", found.record) +
            outputLine("title", found.title),
    );
});

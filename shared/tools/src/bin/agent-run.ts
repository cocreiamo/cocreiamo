// `node shared/tools/src/bin/agent-run.ts <task> [--output FILE] [--adapter claude-code]`
// Runs the task of shared/agents/tasks/<task>.md with the agent CLI of the adapter and writes its
// answer to FILE, or to standard output (lib/agent.ts).
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { parseArgs } from "node:util";

import { main, requireEnv, secretsOf } from "../../../core/src/index.ts";
import { commandRunner } from "../../../core/src/process.ts";
import { ADAPTERS, isAdapterName, loadTask } from "../lib/agent.ts";

await main(() => {
    const { values, positionals } = parseArgs({
        allowPositionals: true,
        options: {
            output: { type: "string" },
            adapter: { type: "string", default: "claude-code" },
            root: { type: "string", default: "." },
        },
    });
    const [name, ...extra] = positionals;
    if (
        name === undefined ||
        extra.length > 0 ||
        !isAdapterName(values.adapter)
    ) {
        console.error(
            `usage: agent-run.ts <task> [--output FILE] [--adapter ${Object.keys(ADAPTERS).join("|")}]`,
        );
        process.exitCode = 2;
        return;
    }
    requireEnv(secretsOf("agentRun"));
    const root = resolve(values.root);
    const task = loadTask(root, name);
    const answer = ADAPTERS[values.adapter].run(task, root, commandRunner);
    if (values.output === undefined) process.stdout.write(answer);
    else {
        mkdirSync(dirname(values.output), { recursive: true });
        writeFileSync(values.output, answer);
    }
});

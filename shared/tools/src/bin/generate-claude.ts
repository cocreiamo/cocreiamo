// `mise run generate` and `generate:check` (the part that writes `.claude/`): generate_tool.py write|check
//   generate-claude.ts write|check [--root DIR] [--shared DIR] [--skills DIR]...
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import {
    check,
    defaultShared,
    folderSkillDirectories,
    SourceFaults,
    write,
} from "../lib/generate-claude.ts";

await main(() => {
    const { values, positionals } = parseArgs({
        options: {
            root: { type: "string" },
            shared: { type: "string" },
            skills: { type: "string", multiple: true },
        },
        allowPositionals: true,
    });
    const [action, ...extra] = positionals;
    if ((action !== "write" && action !== "check") || extra.length > 0)
        throw new Error(
            "usage: generate-claude.ts write|check [--root DIR] [--shared DIR] [--skills DIR]...",
        );
    const root = resolve(values.root ?? ".");
    const shared = resolve(values.shared ?? defaultShared(root));
    const skillDirectories =
        values.skills === undefined
            ? folderSkillDirectories(root, shared)
            : values.skills.map((path) => resolve(path));
    try {
        if (action === "write") {
            const files = write(root, shared, skillDirectories);
            console.log(
                `generate: ${String(Object.keys(files).length)} files written in ${root}`,
            );
            return;
        }
        const faults = check(root, shared, skillDirectories);
        for (const fault of faults)
            console.error(`generate:check: ${fault}; run mise run generate`);
        if (faults.length > 0) process.exitCode = 1;
    } catch (error) {
        if (!(error instanceof SourceFaults)) throw error;
        console.error(`generate: ${error.message}`);
        process.exitCode = 1;
    }
});

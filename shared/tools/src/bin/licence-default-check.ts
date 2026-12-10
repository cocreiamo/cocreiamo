// licence-default-check: the licence of a repository is the default or declares its departure (see src/lib/licence-default.ts).
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { run } from "../../../core/src/process.ts";
import { licenceFaults } from "../lib/licence-default.ts";

await main(() => {
    const { values } = parseArgs({
        options: {
            root: {
                type: "string",
                default: process.env["MISE_PROJECT_ROOT"] || process.cwd(),
            },
        },
    });
    const root = resolve(values.root);
    const listed = run(
        "git",
        ["ls-files", "--", "REUSE.toml", "*/REUSE.toml"],
        { cwd: root },
    );
    if (listed.status !== 0) throw new Error("git ls-files failed");
    const files = new Map(
        listed.stdout
            .split("\n")
            .filter((path) => path !== "" && !path.startsWith("third_party/"))
            .map(
                (path) =>
                    [path, readFileSync(resolve(root, path), "utf8")] as const,
            ),
    );
    const faults = licenceFaults(files);
    for (const fault of faults) console.error(fault);
    process.exitCode = faults.length === 0 ? 0 : 1;
});

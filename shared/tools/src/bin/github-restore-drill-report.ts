// `mise run restore-drill:report -- <run url>` (root)
// Writes the work item of a failed restore drill under work/ (lib/restore-drill.ts) and says its file and day
// in GITHUB_OUTPUT, for the action that opens or updates the one pull request of the drill.
import {
    appendFileSync,
    mkdirSync,
    readFileSync,
    readdirSync,
    writeFileSync,
} from "node:fs";
import { join } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { nextDrillRecord } from "../lib/restore-drill.ts";

await main(() => {
    const { values, positionals } = parseArgs({
        options: { root: { type: "string", default: "." } },
        allowPositionals: true,
    });
    const run = positionals[0];
    if (run === undefined || run === "")
        throw new Error("usage: restore-drill:report -- <run url>");
    const folder = join(values.root, "work");
    mkdirSync(folder, { recursive: true });
    const files = new Map(
        readdirSync(folder)
            .filter((name) => name.endsWith(".md"))
            .map((name) => [name, readFileSync(join(folder, name), "utf8")]),
    );
    const record = nextDrillRecord(
        files,
        new Date().toISOString().slice(0, 10),
        run,
    );
    writeFileSync(join(folder, record.file), record.text);
    const output = process.env["GITHUB_OUTPUT"];
    if (output !== undefined)
        appendFileSync(
            output,
            `record=work/${record.file}\nday=${record.day}\n`,
        );
    console.log(`work/${record.file}`);
});

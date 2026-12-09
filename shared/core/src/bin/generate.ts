// `mise run generate` writes the generated files, `mise run generate:check` fails on a difference.
import { resolve } from "node:path";

import { main } from "../command.ts";
import { check, write } from "../generate.ts";

await main(async () => {
    const [mode, ...rest] = process.argv.slice(2);
    const rootFlag = rest.indexOf("--root");
    const root = resolve(rootFlag === -1 ? "." : (rest[rootFlag + 1] ?? "."));
    if (mode === "write") {
        for (const path of await write(root)) console.log(`wrote ${path}`);
    } else if (mode === "check") {
        const faults = await check(root);
        if (faults.length > 0) throw new Error(faults.join("\n"));
    } else {
        throw new Error("usage: generate.ts write|check [--root DIR]");
    }
});

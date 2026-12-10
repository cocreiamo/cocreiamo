// `mise run generate` (write) and `mise run generate:check` (fail on any difference): the files of this folder.
import { main } from "../../../../shared/core/src/index.ts";
import { INFRASTRUCTURE } from "../paths.ts";
import { outputs, readIn, stale, write } from "../generate/outputs.ts";

await main(() => {
    const mode = process.argv[2] ?? "write";
    const files = outputs(INFRASTRUCTURE);
    if (mode === "write") {
        for (const name of write(INFRASTRUCTURE, files))
            console.log(`generate: wrote ${name}`);
        return;
    }
    if (mode !== "check") throw new Error("usage: generate.ts write | check");
    const differing = stale(files, readIn(INFRASTRUCTURE));
    if (differing.length > 0)
        throw new Error(
            `generate:check: out of date: ${differing.join(", ")}\ngenerate:check: run \`mise run generate\``,
        );
    console.log("generate:check: every generated file is current");
});

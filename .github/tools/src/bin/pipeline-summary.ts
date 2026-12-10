// `mise run //:pipeline:summarize -- found|append <file>`: whether the plan wrote a summary, or its text added to the summary of the step.
import { FileError, main } from "../../../../shared/core/src/index.ts";

import { writeOutputs } from "../output.ts";
import { appendSummary, summaryFoundOutput } from "../pipeline.ts";

await main(() => {
    const [mode, file] = process.argv.slice(2);
    if (file === undefined)
        throw new FileError("argument", "file", "is missing");
    if (mode === "found") writeOutputs(summaryFoundOutput(file));
    else if (mode === "append") appendSummary(file);
    else throw new FileError("argument", "mode", "must be found or append");
});

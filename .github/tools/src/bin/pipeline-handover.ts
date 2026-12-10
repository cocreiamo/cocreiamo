// `mise run //:pipeline:detect-handover`: `changed=true` when the commit changes a handover or the permissions of a token (DIRECTORY).
import { main } from "../../../../shared/core/src/index.ts";

import { writeOutputs } from "../output.ts";
import { handoverChangedOutput } from "../pipeline.ts";

await main(() => {
    writeOutputs(handoverChangedOutput(process.argv[2] ?? "infrastructure"));
});

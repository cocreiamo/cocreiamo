// `mise run //:zap:list-targets`: `targets=<JSON list>` of the public URLs the ZAP baseline scans (ZAP_SITE_URLS).
import { main } from "../../../../shared/core/src/index.ts";

import { writeOutputs } from "../output.ts";
import { targetsOutput } from "../zap.ts";

await main(() => {
    writeOutputs(targetsOutput(process.env["ZAP_SITE_URLS"]));
});

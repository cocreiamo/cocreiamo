// `mise run //:trivy:scan`: the scan of the infrastructure's misconfigurations, with a report for code scanning (TRIVY_IMAGE).
import { main, requireEnv } from "../../../../shared/core/src/index.ts";

import { scanConfiguration } from "../trivy.ts";

await main(() => {
    scanConfiguration(
        requireEnv(["TRIVY_IMAGE"] as const).TRIVY_IMAGE,
        process.cwd(),
    );
});

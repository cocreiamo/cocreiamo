// show-zap-targets: prints targets=<JSON list> of the public URLs the ZAP baseline scans.
import { targets, workerAudiences } from "../lib/zap-targets.ts";

const result = targets(
    workerAudiences(process.cwd()),
    process.env["ZAP_SITE_URLS"] ?? "",
);
if ("refused" in result) {
    console.error(
        `refused: not an https URL with a plain host and path: ${result.refused}`,
    );
    process.exitCode = 2;
} else {
    console.log(`targets=${JSON.stringify(result.targets)}`);
}

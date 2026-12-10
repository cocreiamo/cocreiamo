// `mise run github:check-restore`
// Opens the latest stored backup with the age identity of Secret Manager and checks it, then removes the
// identity. Needs GOOGLE_ACCESS_TOKEN, RUNNER_TEMP and the variables of check-backup (R2_*).
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

import { main, stream } from "../../../core/src/index.ts";
import { runDrill } from "../lib/restore-drill.ts";

await main(async () => {
    const check = resolve(
        dirname(fileURLToPath(import.meta.url)),
        "github-check-backup.ts",
    );
    await runDrill({
        token: process.env["GOOGLE_ACCESS_TOKEN"] ?? "",
        secret: {
            project:
                process.env["SECRET_PROJECT"] ?? "cocreiamo-infrastructure",
            location: process.env["SECRET_LOCATION"] ?? "europe-west1",
            name: process.env["SECRET_NAME"] ?? "backup-age-identity",
        },
        parent: process.env["RUNNER_TEMP"] ?? "/tmp",
        call: fetch,
        check: (identityFile, directory) => {
            stream(process.execPath, [check], {
                env: { AGE_IDENTITY_FILE: identityFile, TMPDIR: directory },
            });
        },
    });
    console.log("the latest backup was opened and checked");
});

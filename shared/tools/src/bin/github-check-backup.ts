// `mise run github:check-backup [-- --dir <dir>]`
// Restores the latest backup of the organization from Cloudflare R2 and checks it (lib/check-backup.ts). With
// --dir it checks a backup folder already downloaded instead. Needs R2_ACCOUNT_ID, R2_ACCESS_KEY_ID,
// R2_SECRET_ACCESS_KEY and R2_BUCKET to download, and AGE_IDENTITY_FILE when the backup is encrypted.
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { parseArgs } from "node:util";

import { main, requireEnv } from "../../../core/src/index.ts";
import { restoreAndCheck } from "../lib/check-backup.ts";
import { r2Of } from "../lib/r2.ts";

await main(() => {
    const { values } = parseArgs({ options: { dir: { type: "string" } } });
    const work = mkdtempSync(join(tmpdir(), "check-backup-"));
    try {
        const local = values.dir !== undefined && values.dir !== "";
        restoreAndCheck({
            work,
            ...(local
                ? { from: "folder" as const, directory: values.dir ?? "" }
                : {
                      from: "bucket" as const,
                      r2: r2Of(
                          requireEnv([
                              "R2_ACCOUNT_ID",
                              "R2_ACCESS_KEY_ID",
                              "R2_SECRET_ACCESS_KEY",
                              "R2_BUCKET",
                          ]),
                      ),
                  }),
            ...(process.env["AGE_IDENTITY_FILE"] === undefined
                ? {}
                : { identityFile: process.env["AGE_IDENTITY_FILE"] }),
        });
        console.log("backup is complete and restorable");
    } finally {
        rmSync(work, { recursive: true, force: true });
    }
});

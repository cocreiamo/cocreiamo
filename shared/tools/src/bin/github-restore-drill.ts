// `mise run github:check-restore-drill`
// The weekly restore drill (lib/restore-drill.ts): reads the age identity with the token of the federated
// identity (GOOGLE_ACCESS_TOKEN), downloads the latest backup with the keys that only read, opens it and checks
// it, then removes the identity. The secret's coordinates are facts (shared/facts/backups.cue).
import { rmSync, mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { facts, main, requireEnv } from "../../../core/src/index.ts";
import { restoreAndCheck } from "../lib/check-backup.ts";
import { r2Of } from "../lib/r2.ts";
import { readIdentity, withIdentity } from "../lib/restore-drill.ts";

await main(async () => {
    const env = requireEnv([
        "GOOGLE_ACCESS_TOKEN",
        "R2_ACCOUNT_ID",
        "R2_ACCESS_KEY_ID",
        "R2_SECRET_ACCESS_KEY",
        "R2_BUCKET",
    ]);
    const identity = await readIdentity(
        fetch,
        env.GOOGLE_ACCESS_TOKEN,
        facts.backupIdentity,
    );
    const base = process.env["RUNNER_TEMP"] ?? tmpdir();
    await withIdentity(base, identity, (identityFile, directory) => {
        const work = mkdtempSync(join(directory, "work-"));
        try {
            const day = restoreAndCheck({
                from: "bucket",
                r2: r2Of(env),
                identityFile,
                work,
            });
            console.log(
                `${day} opened with the age identity and is restorable`,
            );
        } finally {
            rmSync(work, { recursive: true, force: true });
        }
    });
});

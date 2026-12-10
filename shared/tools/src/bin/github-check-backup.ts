// `mise run github:check-backup [-- --dir <dir>]`
// Restores the latest backup of the organization from Cloudflare R2 and checks it: decrypts with the
// founder's age identity, then sha256, git fsck, ref counts, JSON. With --dir it checks a backup folder
// already downloaded instead. Needs R2_ACCOUNT_ID, R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY and R2_BUCKET
// to download, and AGE_IDENTITY_FILE when the backup is encrypted. No value is printed.
import { mkdirSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { parseArgs } from "node:util";

import { main, requireEnv } from "../../../core/src/index.ts";
import {
    checkBackupFolder,
    decryptAll,
    hasEncryptedFiles,
    latestPrefix,
    readManifest,
} from "../lib/backup.ts";
import { aws, r2Of } from "../lib/r2.ts";

await main(() => {
    const { values } = parseArgs({ options: { dir: { type: "string" } } });
    const work = mkdtempSync(join(tmpdir(), "check-backup-"));
    try {
        let directory = values.dir;
        if (directory === undefined || directory === "") {
            const r2 = r2Of(
                requireEnv([
                    "R2_ACCOUNT_ID",
                    "R2_ACCESS_KEY_ID",
                    "R2_SECRET_ACCESS_KEY",
                    "R2_BUCKET",
                ]),
            );
            const latest = latestPrefix(
                aws(r2, ["ls", `s3://${r2.bucket}/github/`]),
            );
            if (latest === undefined)
                throw new Error("no backup found in the bucket");
            console.log(`checking github/${latest}`);
            directory = join(work, "download");
            mkdirSync(directory, { recursive: true });
            aws(r2, [
                "cp",
                `s3://${r2.bucket}/github/${latest}`,
                directory,
                "--recursive",
                "--only-show-errors",
            ]);
        }
        // What is stored is encrypted; the identity that opens it is the founder's (Secret Manager and an
        // offline copy), given as a file for this command only.
        if (hasEncryptedFiles(directory)) {
            const identity = process.env["AGE_IDENTITY_FILE"];
            if (identity === undefined || identity === "")
                throw new Error(
                    "the backup is encrypted: set AGE_IDENTITY_FILE to the age identity of the founder",
                );
            decryptAll(directory, identity);
        }
        let manifest;
        try {
            manifest = readManifest(join(directory, "manifest.json"));
        } catch {
            throw new Error("manifest is empty or unreadable");
        }
        const faults = checkBackupFolder(directory, manifest, work);
        for (const fault of faults) console.error(`FAULT: ${fault}`);
        if (faults.length > 0)
            throw new Error(`${String(faults.length)} fault(s) in the backup`);
        console.log("backup is complete and restorable");
    } finally {
        rmSync(work, { recursive: true, force: true });
    }
});

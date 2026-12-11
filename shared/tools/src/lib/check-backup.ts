// Restores the latest backup of the organization from R2, or a folder already downloaded, and checks it:
// decrypts with the age identity when it is encrypted, then sha256, git fsck, ref counts, JSON. Shared by the
// nightly check and the weekly restore drill.
import { mkdirSync } from "node:fs";
import { join } from "node:path";

import {
    checkBackupFolder,
    decryptAll,
    hasEncryptedFiles,
    latestPrefix,
    readManifest,
} from "./backup.ts";
import { aws, type R2 } from "./r2.ts";

export type Restore = { readonly identityFile?: string; readonly work: string } & (
    | { readonly from: "bucket"; readonly r2: R2 }
    | { readonly from: "folder"; readonly directory: string }
);

/** Throws naming the first reason the backup cannot be restored; returns the day it checked. */
export function restoreAndCheck(restore: Restore): string {
    let directory: string;
    let day = "the given folder";
    if (restore.from === "folder") directory = restore.directory;
    else {
        const r2 = restore.r2;
        const latest = latestPrefix(aws(r2, ["ls", `s3://${r2.bucket}/github/`]));
        if (latest === undefined) throw new Error("no backup found in the bucket");
        day = `github/${latest}`;
        console.log(`checking ${day}`);
        directory = join(restore.work, "download");
        mkdirSync(directory, { recursive: true });
        aws(r2, [
            "cp",
            `s3://${r2.bucket}/github/${latest}`,
            directory,
            "--recursive",
            "--only-show-errors",
        ]);
    }
    if (hasEncryptedFiles(directory)) {
        if (restore.identityFile === undefined || restore.identityFile === "")
            throw new Error(
                "the backup is encrypted: set AGE_IDENTITY_FILE to the age identity of the founder",
            );
        decryptAll(directory, restore.identityFile);
    }
    let manifest;
    try {
        manifest = readManifest(join(directory, "manifest.json"));
    } catch {
        throw new Error("manifest is empty or unreadable");
    }
    const faults = checkBackupFolder(directory, manifest, restore.work);
    for (const fault of faults) console.error(`FAULT: ${fault}`);
    if (faults.length > 0)
        throw new Error(`${String(faults.length)} fault(s) in the backup`);
    return day;
}

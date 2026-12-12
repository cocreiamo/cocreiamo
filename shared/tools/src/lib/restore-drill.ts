// The weekly restore drill of the backups of the organization (requirement
// theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes): the age identity is read from Secret Manager with
// the short-lived token of the federated identity, written in a directory only this user reads, used to open
// the latest backup and removed whatever happens. Nothing of the identity or of the token is printed.
import { chmodSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";

export interface SecretOfIdentity {
    readonly project: string;
    readonly location: string;
    readonly secret: string;
}

/** The address of the latest version of a regional secret. */
export const latestVersionUrl = (s: SecretOfIdentity): string =>
    `https://secretmanager.${s.location}.rep.googleapis.com/v1/projects/${s.project}/locations/${s.location}/secrets/${s.secret}/versions/latest:access`;

export type Fetch = (url: string, init: RequestInit) => Promise<Response>;

/** The bytes of the identity; a refusal names the status and never the answer, an empty payload fails. */
export async function readIdentity(
    fetcher: Fetch,
    token: string,
    secret: SecretOfIdentity,
): Promise<Buffer> {
    const answer = await fetcher(latestVersionUrl(secret), {
        headers: { Authorization: `Bearer ${token}` },
    });
    if (!answer.ok)
        throw new Error(
            `the secret ${secret.secret} could not be read: status ${String(answer.status)}`,
        );
    const body = (await answer.json()) as { payload?: { data?: unknown } };
    const data = body.payload?.data;
    const identity =
        typeof data === "string"
            ? Buffer.from(data, "base64")
            : Buffer.alloc(0);
    if (identity.length === 0)
        throw new Error(`the secret ${secret.secret} holds no identity`);
    return identity;
}

/**
 * Runs `work` with the identity in a file of a private directory under `base`, and removes the directory when
 * `work` ends, passed or failed.
 */
export async function withIdentity<T>(
    base: string,
    identity: Buffer,
    work: (identityFile: string, directory: string) => T | Promise<T>,
): Promise<T> {
    const directory = mkdtempSync(join(base, "restore-drill-"));
    try {
        chmodSync(directory, 0o700);
        const file = join(directory, "identity");
        writeFileSync(file, identity, { mode: 0o600 });
        return await work(file, directory);
    } finally {
        rmSync(directory, { recursive: true, force: true });
    }
}

/** The one branch of the pull request of a failed drill: a later failure updates it. */
export const DRILL_BRANCH = "restore-drill/open";

/** The work item a failed drill writes under work/ (requirement aFailedRestoreDrillIsRecordedAsAWorkItem). */
export function drillRecord(
    day: string,
    run: string,
    earlier = "",
): { file: string; text: string } {
    const id = `${day}-the-restore-drill-could-not-open-the-latest-backup`;
    const now = new Date().toISOString().slice(0, 16);
    const log = [
        earlier,
        `- ${now}Z platform / restore-drill (none): the drill failed, ${run}.`,
    ]
        .filter((line) => line !== "")
        .join("\n");
    const text = `---
id: "${id}"
scope: shared
title: "The restore drill could not open the latest backup"
type: work-item
state: open
owner: platform
author: platform / restore-drill (none)
created: "${day}"
priority: high
satisfies: none
satisfies-reason: "an alert of the weekly restore drill; it satisfies no requirement"
outcome: change
---

# The restore drill could not open the latest backup

## Description

The weekly restore drill downloaded the latest backup of the organization and could not open it with the age identity, or found it incomplete (requirement theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes). Until it passes, no stored backup is known to be restorable. The run names the step that failed; nothing of the identity is in its log.

## Acceptance

Done when a run of the drill passes, named in the Log.

## Log

${log}
`;
    return { file: `${id}.md`, text };
}

const SUFFIX = "-the-restore-drill-could-not-open-the-latest-backup.md";

/**
 * The record a failure writes, given the files of work/ by name: the open record of the drill keeps its day and
 * its Log and gains a line, so the one pull request of the drill holds one record however many runs fail.
 */
export function nextDrillRecord(
    work: ReadonlyMap<string, string>,
    today: string,
    run: string,
): { file: string; text: string; day: string } {
    const open = [...work.keys()].find((name) => name.endsWith(SUFFIX));
    const day = open?.slice(0, 10) ?? today;
    const earlier =
        open === undefined
            ? ""
            : (work.get(open)?.split("## Log\n\n")[1] ?? "").trimEnd();
    return { ...drillRecord(day, run, earlier), day };
}

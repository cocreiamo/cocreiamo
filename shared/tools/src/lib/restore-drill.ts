// The weekly restore drill (requirement theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes): the age
// identity that opens the backups is read from Secret Manager with the short-lived token of a federated job,
// kept in a private directory of the runner's temp, handed to the check of the backup, and removed when the
// check ends, passed or failed. Nothing is printed and nothing is put on a command line.
import { chmodSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";

export interface Secret {
    readonly project: string;
    readonly location: string;
    readonly name: string;
}

export interface Drill {
    readonly token: string;
    readonly secret: Secret;
    /** The directory the private one is made in (the runner's temp). */
    readonly parent: string;
    readonly call: typeof fetch;
    /** Runs the check of the backup with the identity file; the directory is where it unpacks. Throws when the check fails. */
    check(identityFile: string, directory: string): void;
}

export function secretUrl(secret: Secret): string {
    return `https://secretmanager.googleapis.com/v1/projects/${secret.project}/locations/${secret.location}/secrets/${secret.name}/versions/latest:access`;
}

/** The identity the platform's answer holds, or throws saying which part is wrong, never what it holds. */
export function identityOf(answer: unknown): string {
    const data = (answer as { payload?: { data?: unknown } } | null)?.payload
        ?.data;
    if (typeof data !== "string" || data === "")
        throw new Error(
            "the secret of the age identity answered with no value",
        );
    const identity = Buffer.from(data, "base64").toString("utf8");
    if (identity.trim() === "")
        throw new Error("the secret of the age identity is empty");
    return identity;
}

export async function runDrill(drill: Drill): Promise<void> {
    if (drill.token === "") throw new Error("no access token: the drill stops");
    const directory = mkdtempSync(join(drill.parent, "drill."));
    try {
        chmodSync(directory, 0o700);
        const answer = await drill.call(secretUrl(drill.secret), {
            headers: { Authorization: `Bearer ${drill.token}` },
        });
        if (!answer.ok)
            throw new Error(
                `the secret of the age identity was refused (status ${String(answer.status)})`,
            );
        const file = join(directory, "identity");
        writeFileSync(file, identityOf(await answer.json()), { mode: 0o600 });
        drill.check(file, directory);
    } finally {
        rmSync(directory, { recursive: true, force: true });
    }
}

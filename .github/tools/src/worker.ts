// The smoke test of a deployed Worker, its automatic rollback and the deploy that hands the Worker its
// secrets through a file. The Worker is asked what it should answer, with no credential and nothing
// written; it is tried again for about a minute because a new version takes a moment to reach every place.
import { chmodSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { FileError, requireEnv } from "../../../shared/core/src/index.ts";

import { platform } from "./generated/workers.ts";

export type WorkerName = keyof typeof platform.workers;

export function parseWorker(value: string | undefined): WorkerName {
    const names = Object.keys(platform.workers) as WorkerName[];
    const found = names.find((name) => name === value);
    if (found === undefined) {
        throw new FileError(
            "argument",
            "worker",
            `${JSON.stringify(value)} is not a Worker; the Workers are ${names.join(", ")}`,
        );
    }
    return found;
}

/** What one request returned: the status, the content type and the body. */
export interface Reply {
    readonly status: number;
    readonly contentType: string;
    readonly body: string;
}

export type Ask = (url: string, method: "GET" | "POST") => Promise<Reply>;

/** One question to the Worker and what a correct answer to it looks like. */
export interface Probe {
    readonly path: string;
    readonly method: "GET" | "POST";
    readonly accepts: (reply: Reply) => boolean;
}

/** True when `text` is JSON whose host is the platform's and whose `paths` is a list. */
export function isStatusDocument(text: string): boolean {
    try {
        const document = JSON.parse(text) as {
            host?: unknown;
            paths?: unknown;
        };
        return (
            document.host === "cocreiamo.com" && Array.isArray(document.paths)
        );
    } catch {
        return false;
    }
}

/** The questions to each Worker: the same ones the deploy workflows asked in shell, now one function each. */
export const probes: Record<WorkerName, readonly Probe[]> = {
    "build-cache": [
        {
            path: "/smoke-test-unknown-path",
            method: "GET",
            accepts: (r) =>
                r.status === 404 && r.body.includes('"error":"not_found"'),
        },
        // No token: refused before anything is read or written.
        {
            path: "/credentials",
            method: "POST",
            accepts: (r) =>
                r.status === 401 &&
                r.body.includes('"reason":"ERR_TOKEN_MISSING"'),
        },
    ],
    sites: [
        {
            path: "",
            method: "GET",
            accepts: (r) =>
                r.status === 200 &&
                /^text\/html/i.test(r.contentType) &&
                /<html/i.test(r.body),
        },
    ],
    status: [
        {
            path: "",
            method: "GET",
            accepts: (r) => r.status === 200 && isStatusDocument(r.body),
        },
    ],
};

export function urlOf(worker: WorkerName, probe: Probe): string {
    return `${platform.workers[worker].smokeUrl}${probe.path}`;
}

/** Asks every probe once; true when every answer is the expected one. A request that fails is a wrong answer. */
export async function askOnce(worker: WorkerName, ask: Ask): Promise<boolean> {
    for (const probe of probes[worker]) {
        let reply: Reply;
        try {
            reply = await ask(urlOf(worker, probe), probe.method);
        } catch {
            return false;
        }
        if (!probe.accepts(reply)) return false;
    }
    return true;
}

export interface Retry {
    readonly attempts: number;
    readonly delayMs: number;
}

/** Asks until the Worker answers as expected or the attempts are spent. */
export async function smoke(
    worker: WorkerName,
    ask: Ask,
    sleep: (ms: number) => Promise<void>,
    log: (line: string) => void,
    retry: Retry = { attempts: 6, delayMs: 10_000 },
): Promise<boolean> {
    for (let attempt = 1; attempt <= retry.attempts; attempt += 1) {
        if (await askOnce(worker, ask)) {
            log("The Worker answers as expected.");
            return true;
        }
        log(
            `Attempt ${String(attempt)} did not match what the Worker should answer.`,
        );
        await sleep(retry.delayMs);
    }
    log("::error::The Worker does not answer as expected after its deploy.");
    return false;
}

/** The real question: no credential, ten seconds at most. */
export const askOverTheNetwork: Ask = async (url, method) => {
    const response = await fetch(url, {
        method,
        signal: AbortSignal.timeout(10_000),
        redirect: "manual",
    });
    return {
        status: response.status,
        contentType: response.headers.get("content-type") ?? "",
        body: await response.text(),
    };
};

/** The words of the annotation and of the message of the rollback. */
export function rollbackNotice(worker: WorkerName): string {
    return `::error::The smoke test of ${worker} failed: rolling back to the previous version (architecture/runbooks/rolling-back-a-worker.md)`;
}

export const rollbackMessage =
    "Automatic rollback: the smoke test after the deploy failed";

/** The secrets a build-cache deploy hands the Worker, by name; the three of the storage. */
export const storageSecrets = [
    "R2_ACCOUNT_ID",
    "R2_PARENT_ACCESS_KEY_ID",
    "R2_PARENT_SECRET_ACCESS_KEY",
] as const;

/** The content of the file of secrets: JSON, so no character of a value is expanded. */
export function secretsFile(
    values: Record<(typeof storageSecrets)[number], string>,
): string {
    return `${JSON.stringify(values)}\n`;
}

/** Writes the file where only this user reads it, outside the checkout; the caller removes it. */
export function writeSecretsFile(
    values: Record<(typeof storageSecrets)[number], string>,
    directory: string = process.env["RUNNER_TEMP"] ?? tmpdir(),
): string {
    const folder = mkdtempSync(join(directory, "secrets-"));
    chmodSync(folder, 0o700);
    const file = join(folder, "secrets.json");
    writeFileSync(file, secretsFile(values), { mode: 0o600 });
    return file;
}

export function removeSecretsFile(file: string): void {
    rmSync(join(file, ".."), { recursive: true, force: true });
}

export function storageSecretValues(
    env: NodeJS.ProcessEnv,
): Record<(typeof storageSecrets)[number], string> {
    return requireEnv(storageSecrets, env);
}

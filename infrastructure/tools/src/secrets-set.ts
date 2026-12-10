// Add or replace a secret without showing it (docs/runbooks/secrets.md). The value is typed, or
// pasted, at a prompt that does not echo it, or it is piped in. It is never an argument of the
// command, so it reaches no history.
import { renameSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { type Context, finish, refuse } from "./pipeline/context.ts";
import { signIn } from "./pipeline/lib.ts";

export const SECRET_NAME = /^[A-Z][A-Z0-9_]*$/;

/** The file a secret goes to: the one of the credentials that only read, or its own file for one that can change resources. */
export function secretFile(name: string, apply: boolean): string {
    return apply ? `secrets/apply/${name}.enc.yaml` : "secrets/plan.enc.yaml";
}

/** The document that is encrypted: the existing credentials with the new one, or the new one alone. */
export function withSecret(
    existing: Record<string, unknown> | undefined,
    name: string,
    value: string,
): string {
    return JSON.stringify({ ...existing, [name]: value });
}

/** Where the value comes from: a prompt that does not echo it, or the pipe. */
export interface Source {
    value(name: string): Promise<string>;
}

export function secretsSet(
    context: Context,
    name: string,
    apply: boolean,
    source: Source,
): Promise<number> {
    return finish(context, async () => {
        if (!SECRET_NAME.test(name))
            refuse(
                2,
                "the name of a secret is in capitals, digits and underscores",
            );
        signIn(context);
        const value = await source.value(name);
        if (value === "") refuse(1, "no value given: nothing is written");
        const file = secretFile(name, apply);
        let existing: Record<string, unknown> | undefined;
        if (!apply) {
            const clear = context.exec(
                "sops",
                ["decrypt", "--output-type", "json", file],
                {
                    cwd: context.root,
                },
            );
            if (clear.status !== 0)
                refuse(clear.status, `${file}: cannot be decrypted`);
            existing = JSON.parse(clear.stdout) as Record<string, unknown>;
        }
        // Replacing a file needs the permission to encrypt, which the maintainer has, not the
        // permission to decrypt, which no person has (ADR-0005).
        const encrypted = context.exec(
            "sops",
            [
                "encrypt",
                "--filename-override",
                file,
                "--input-type",
                "json",
                "--output-type",
                "yaml",
                "/dev/stdin",
            ],
            { cwd: context.root, input: withSecret(existing, name, value) },
        );
        if (encrypted.status !== 0)
            refuse(encrypted.status, `${file}: cannot be encrypted`);
        writeFileSync(join(context.root, `${file}.new`), encrypted.stdout);
        renameSync(join(context.root, `${file}.new`), join(context.root, file));
        context.out(
            `${file}: ${name} written. Commit it in a pull request; the old value is still valid until it is revoked at its source.`,
        );
    });
}

/** The source of a real run: a prompt with no echo on a terminal, the whole of the standard input otherwise. */
export const terminalSource: Source = {
    value(name) {
        const input = process.stdin;
        if (!input.isTTY) {
            return new Promise((resolve, reject) => {
                const chunks: Buffer[] = [];
                input.on("data", (chunk: Buffer) => chunks.push(chunk));
                input.on("end", () =>
                    resolve(
                        Buffer.concat(chunks)
                            .toString("utf8")
                            .replace(/\n+$/, ""),
                    ),
                );
                input.on("error", reject);
            });
        }
        process.stderr.write(`value of ${name} (not shown): `);
        return new Promise((resolve, reject) => {
            let value = "";
            input.setRawMode(true);
            input.resume();
            input.setEncoding("utf8");
            const onData = (chunk: string): void => {
                for (const character of chunk) {
                    if (
                        character === "\r" ||
                        character === "\n" ||
                        character === "\u0004"
                    ) {
                        input.setRawMode(false);
                        input.pause();
                        input.off("data", onData);
                        process.stderr.write("\n");
                        resolve(value);
                        return;
                    }
                    if (character === "\u0003") {
                        input.setRawMode(false);
                        process.stderr.write("\n");
                        reject(new Error("interrupted: nothing is written"));
                        return;
                    }
                    if (character === "\u007f") value = value.slice(0, -1);
                    else value += character;
                }
            };
            input.on("data", onData);
        });
    },
};

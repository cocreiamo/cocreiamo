import {
    existsSync,
    mkdtempSync,
    readdirSync,
    readFileSync,
    statSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { expect } from "vitest";

import { verifies } from "../../core/src/testing.ts";
import { runDrill, type Drill } from "../src/lib/restore-drill.ts";

const IDENTITY = "AGE-SECRET-KEY-NOT-A-REAL-KEY";
const TOKEN = "ya29.not-a-real-token";
const answering = (body: unknown, status = 200) => {
    const asked: { url: string; auth: string }[] = [];
    const call = ((url: string, init?: RequestInit) => {
        asked.push({
            url,
            auth:
                (init?.headers as Record<string, string> | undefined)?.[
                    "Authorization"
                ] ?? "",
        });
        return Promise.resolve(Response.json(body, { status }));
    }) as unknown as typeof fetch;
    return { asked, call };
};
const data = (text: string) => ({
    payload: { data: Buffer.from(text).toString("base64") },
});

function drill(over: Partial<Drill> & { body?: unknown; status?: number }) {
    const parent = mkdtempSync(join(tmpdir(), "drill-"));
    const seen: { mode: number; text: string; directory: string }[] = [];
    const { asked, call } = answering(over.body ?? data(IDENTITY), over.status);
    const value: Drill = {
        token: TOKEN,
        secret: {
            project: "p",
            location: "europe-west1",
            name: "backup-age-identity",
        },
        parent,
        call,
        check: (file, directory) => {
            seen.push({
                mode: statSync(file).mode & 0o777,
                text: readFileSync(file, "utf8"),
                directory,
            });
        },
        ...over,
    };
    return { value, parent, seen, asked };
}

verifies(
    "theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes",
    async () => {
        const { value, parent, seen, asked } = drill({});
        await runDrill(value);
        expect(seen).toHaveLength(1);
        expect(seen[0]?.text).toBe(IDENTITY);
        expect(seen[0]?.mode).toBe(0o600);
        expect(seen[0]?.directory.startsWith(parent)).toBe(true);
        expect(readdirSync(parent)).toEqual([]);
        expect(asked[0]?.auth).toBe(`Bearer ${TOKEN}`);
        expect(asked[0]?.url).toContain(
            "/locations/europe-west1/secrets/backup-age-identity/versions/latest:access",
        );
        expect(asked[0]?.url).not.toContain(TOKEN);
    },
    async () => {
        const failing = drill({
            check: () => {
                throw new Error("the check failed");
            },
        });
        await expect(runDrill(failing.value)).rejects.toThrow(
            "the check failed",
        );
        expect(readdirSync(failing.parent)).toEqual([]);

        const refused = drill({ status: 403, body: {} });
        await expect(runDrill(refused.value)).rejects.toThrow(
            "refused (status 403)",
        );
        expect(refused.seen).toEqual([]);
        expect(readdirSync(refused.parent)).toEqual([]);

        for (const body of [{ payload: { data: "" } }, data("  \n"), {}]) {
            const empty = drill({ body });
            await expect(runDrill(empty.value)).rejects.toThrow();
            expect(empty.seen).toEqual([]);
            expect(readdirSync(empty.parent)).toEqual([]);
        }

        const none = drill({ token: "" });
        await expect(runDrill(none.value)).rejects.toThrow("no access token");
        expect(none.asked).toEqual([]);
        expect(existsSync(none.parent)).toBe(true);
        expect(readdirSync(none.parent)).toEqual([]);
    },
);

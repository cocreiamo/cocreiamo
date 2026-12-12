// The weekly restore drill: the identity is read, used and wiped, and a failure becomes one work item.
import { existsSync, readFileSync, readdirSync, statSync } from "node:fs";
import { rmSync } from "node:fs";
import { afterEach, expect, vi } from "vitest";

import { verifies } from "../../core/src/testing.ts";
import {
    type Fetch,
    latestVersionUrl,
    nextDrillRecord,
    readIdentity,
    withIdentity,
} from "../src/lib/restore-drill.ts";
import { scratch } from "./helpers/scratch-repo.ts";

const secret = { project: "p", location: "europe-west1", secret: "s" };
const made: string[] = [];
afterEach(() => {
    for (const path of made.splice(0))
        rmSync(path, { recursive: true, force: true });
    vi.restoreAllMocks();
});
const base = (): string => {
    const path = scratch();
    made.push(path);
    return path;
};
const answering =
    (status: number, body: unknown): Fetch =>
    async () =>
        new Response(JSON.stringify(body), { status });
const AGE = "AGE-SECRET-KEY-1EXAMPLE";

verifies(
    "theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes",
    async () => {
        const printed = vi.spyOn(console, "log");
        const errors = vi.spyOn(console, "error");
        let asked = "";
        const fetcher: Fetch = async (url, init) => {
            asked = url;
            expect(new Headers(init.headers).get("Authorization")).toBe(
                "Bearer t",
            );
            return answering(200, {
                payload: { data: Buffer.from(AGE).toString("base64") },
            })(url, init);
        };
        const identity = await readIdentity(fetcher, "t", secret);
        expect(asked).toBe(latestVersionUrl(secret));
        expect(asked).toContain(
            "secretmanager.europe-west1.rep.googleapis.com",
        );
        const where = base();
        let seen = "";
        await withIdentity(where, identity, (file, directory) => {
            seen = readFileSync(file, "utf8");
            expect(statSync(directory).mode & 0o777).toBe(0o700);
            expect(statSync(file).mode & 0o777).toBe(0o600);
        });
        expect(seen).toBe(AGE);
        expect(
            readdirSync(where),
            "the identity is removed after a pass",
        ).toEqual([]);
        await expect(
            withIdentity(where, identity, () => {
                throw new Error("the backup has a fault");
            }),
        ).rejects.toThrow("the backup has a fault");
        expect(readdirSync(where), "and after a failure").toEqual([]);
        const all = [...printed.mock.calls, ...errors.mock.calls]
            .flat()
            .join("\n");
        expect(all).not.toContain(AGE);
    },
    async () => {
        // A refusal names the status and never the answer; an empty secret is no identity.
        await expect(
            readIdentity(
                answering(403, { error: { message: "private detail" } }),
                "t",
                secret,
            ),
        ).rejects.toThrow(/status 403$/);
        await expect(
            readIdentity(
                answering(200, { payload: { data: "" } }),
                "t",
                secret,
            ),
        ).rejects.toThrow("holds no identity");
        await expect(
            readIdentity(answering(200, {}), "t", secret),
        ).rejects.toThrow("holds no identity");
        const where = base();
        await withIdentity(where, Buffer.from(AGE), (file) => {
            expect(existsSync(file)).toBe(true);
        });
        expect(existsSync(where) && readdirSync(where).length === 0).toBe(true);
    },
);

verifies(
    "aFailedRestoreDrillIsRecordedAsAWorkItem",
    () => {
        const first = nextDrillRecord(new Map(), "2026-12-14", "https://run/1");
        expect(first.file).toBe(
            "2026-12-14-the-restore-drill-could-not-open-the-latest-backup.md",
        );
        expect(first.text).toContain("state: open");
        expect(first.text).toContain("https://run/1");
        const second = nextDrillRecord(
            new Map([
                [first.file, first.text],
                ["2026-12-01-other.md", "## Log\n\n- x\n"],
            ]),
            "2026-12-21",
            "https://run/2",
        );
        expect(second.file, "a later failure updates the open record").toBe(
            first.file,
        );
        expect(second.day).toBe("2026-12-14");
        expect(second.text).toContain("https://run/1");
        expect(second.text).toContain("https://run/2");
    },
    () => {
        // A record of another kind is never taken for the drill's, and no run is lost from the Log.
        const other = nextDrillRecord(
            new Map([
                [
                    "2026-12-01-drift-the-resources-differ-from-the-code.md",
                    "## Log\n\n- drift\n",
                ],
            ]),
            "2026-12-14",
            "https://run/3",
        );
        expect(other.file).toBe(
            "2026-12-14-the-restore-drill-could-not-open-the-latest-backup.md",
        );
        expect(other.text).not.toContain("drift");
        expect(other.text.match(/https:\/\/run\/3/g)).toHaveLength(1);
    },
);

// The bucket of the backup through rclone, run against a stand-in that records its calls: the remote
// is defined by the environment of the call only, and an upload the bucket does not hold is a failure.
import { rmSync } from "node:fs";
import { join, resolve } from "node:path";
import { afterEach, beforeEach, describe, expect, test } from "vitest";

import { r2Of, rcloneEnvironment } from "../src/lib/r2.ts";
import { scratch } from "./helpers/scratch-repo.ts";
import { StandIns } from "./helpers/standins.ts";

const R2 = r2Of({
    R2_ACCOUNT_ID: "account",
    R2_ACCESS_KEY_ID: "id",
    R2_SECRET_ACCESS_KEY: ["not", "a", "secret"].join("-"),
    R2_BUCKET: "bucket",
});

const LIB = resolve(import.meta.dirname, "../src/lib/r2.ts");
let directory = "";
let stand: StandIns;
beforeEach(() => {
    directory = scratch();
    stand = new StandIns(join(directory, "stand"));
});
afterEach(() => {
    rmSync(directory, { recursive: true, force: true });
});

describe("the bucket of the backup", () => {
    test("the remote is an S3 remote of Cloudflare at the endpoint of the account, from the environment only", () => {
        expect(rcloneEnvironment(R2)).toMatchObject({
            RCLONE_CONFIG_R2_TYPE: "s3",
            RCLONE_CONFIG_R2_PROVIDER: "Cloudflare",
            RCLONE_CONFIG_R2_ENDPOINT:
                "https://account.r2.cloudflarestorage.com",
            RCLONE_CONFIG_R2_ACCESS_KEY_ID: "id",
        });
    });

    test("an upload is checked against the bucket, and one the bucket does not hold fails", () => {
        const run = (checkExit: number) => {
            stand.add(
                "rclone",
                `[ "$1" = check ] && exit ${String(checkExit)}; exit 0`,
            );
            const script = `import { r2Of, uploadChecked } from ${JSON.stringify(LIB)};
uploadChecked(r2Of({R2_ACCOUNT_ID: "a", R2_ACCESS_KEY_ID: "i", R2_SECRET_ACCESS_KEY: "s", R2_BUCKET: "bucket"}), ${JSON.stringify(join(directory, "sealed"))}, "github/2026-12-10");`;
            return stand.run([
                process.execPath,
                "--input-type=module",
                "--eval",
                script,
            ]);
        };
        expect(run(0).status).toBe(0);
        expect(stand.calls("rclone")).toEqual([
            `copy ${join(directory, "sealed")} r2:bucket/github/2026-12-10`,
            `check ${join(directory, "sealed")} r2:bucket/github/2026-12-10 --one-way`,
        ]);
        expect(run(1).status, "the bucket does not hold the upload").not.toBe(
            0,
        );
    });
});

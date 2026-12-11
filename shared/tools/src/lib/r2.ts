// Cloudflare R2 through rclone: the remote `r2:` is defined by the environment of the one command that
// runs it (RCLONE_CONFIG_R2_*, https://rclone.org/docs/#config-file), never by a file, with the
// settings rclone documents for R2 (https://rclone.org/s3/#cloudflare-r2).
import { capture } from "../../../core/src/index.ts";

export interface R2 {
    readonly account: string;
    readonly accessKeyId: string;
    readonly secretAccessKey: string;
    readonly bucket: string;
}

export function r2Of(env: {
    readonly R2_ACCOUNT_ID: string;
    readonly R2_ACCESS_KEY_ID: string;
    readonly R2_SECRET_ACCESS_KEY: string;
    readonly R2_BUCKET: string;
}): R2 {
    return {
        account: env.R2_ACCOUNT_ID,
        accessKeyId: env.R2_ACCESS_KEY_ID,
        secretAccessKey: env.R2_SECRET_ACCESS_KEY,
        bucket: env.R2_BUCKET,
    };
}

export function rcloneEnvironment(r2: R2): Record<string, string> {
    return {
        RCLONE_CONFIG_R2_TYPE: "s3",
        RCLONE_CONFIG_R2_PROVIDER: "Cloudflare",
        RCLONE_CONFIG_R2_ACCESS_KEY_ID: r2.accessKeyId,
        RCLONE_CONFIG_R2_SECRET_ACCESS_KEY: r2.secretAccessKey,
        RCLONE_CONFIG_R2_REGION: "auto",
        RCLONE_CONFIG_R2_ENDPOINT: `https://${r2.account}.r2.cloudflarestorage.com`,
        // A token with Object Read & Write cannot create or read the bucket itself.
        RCLONE_CONFIG_R2_NO_CHECK_BUCKET: "true",
    };
}

/** The path `r2:<bucket>/<path>` of the remote. */
export function remote(r2: R2, path: string): string {
    return `r2:${r2.bucket}/${path}`;
}

/** `rclone <args>` with the remote of the bucket. */
export function rclone(r2: R2, args: readonly string[]): string {
    return capture("rclone", args, { env: rcloneEnvironment(r2) });
}

/** Copies the files of `folder` to `path` of the bucket, then fails unless the bucket holds each of them with the same size and hash. */
export function uploadChecked(r2: R2, folder: string, path: string): void {
    rclone(r2, ["copy", folder, remote(r2, path)]);
    rclone(r2, ["check", folder, remote(r2, path), "--one-way"]);
}

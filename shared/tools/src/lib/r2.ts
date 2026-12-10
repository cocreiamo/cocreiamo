// Cloudflare R2 through the `aws` command line: the endpoint of the account and the environment that
// gives it the keys, for the one command that runs it.
import { capture } from "../../../core/src/index.ts";

export interface R2 {
    readonly account: string;
    readonly accessKeyId: string;
    readonly secretAccessKey: string;
    readonly bucket: string;
}

export function endpointOf(r2: R2): string {
    return `https://${r2.account}.r2.cloudflarestorage.com`;
}

export function awsEnvironment(r2: R2): Record<string, string> {
    return {
        AWS_ACCESS_KEY_ID: r2.accessKeyId,
        AWS_SECRET_ACCESS_KEY: r2.secretAccessKey,
        AWS_DEFAULT_REGION: "auto",
    };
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

/** `aws s3 <args>` against the endpoint of the account. */
export function aws(r2: R2, args: readonly string[]): string {
    return capture("aws", ["s3", ...args, "--endpoint-url", endpointOf(r2)], {
        env: awsEnvironment(r2),
    });
}

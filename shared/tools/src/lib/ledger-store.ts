// The bucket of the metering ledger, through the `aws` command line against R2: one write that the
// storage refuses over an existing object, a listing and a download. Nothing is deleted or replaced.
import { writeFileSync } from "node:fs";
import { join } from "node:path";

import { capture } from "../../../core/src/index.ts";
import { alreadyWritten, putOnceArgs } from "./ledger.ts";
import { awsEnvironment, endpointOf, type R2 } from "./r2.ts";

function run(r2: R2, args: readonly string[]): string {
    return capture("aws", [...args, "--endpoint-url", endpointOf(r2)], {
        env: awsEnvironment(r2),
    });
}

/** Writes `body` at `key` once: "written", or "kept" when the object already exists. */
export function putOnce(
    r2: R2,
    key: string,
    body: string,
    folder: string,
): "written" | "kept" {
    const file = join(folder, key.replaceAll("/", "_"));
    writeFileSync(file, body);
    try {
        run(r2, putOnceArgs(r2.bucket, key, file));
        return "written";
    } catch (error) {
        if (error instanceof Error && alreadyWritten(error.message))
            return "kept";
        throw error;
    }
}

/** The keys under `prefix`. */
export function keysUnder(r2: R2, prefix: string): string[] {
    const out = run(r2, [
        "s3api",
        "list-objects-v2",
        "--bucket",
        r2.bucket,
        "--prefix",
        prefix,
        "--query",
        "Contents[].Key",
        "--output",
        "json",
    ]);
    const parsed = JSON.parse(out.trim() === "" ? "null" : out) as
        string[] | null;
    return parsed ?? [];
}

/** The text of the object at `key`. */
export function read(r2: R2, key: string): string {
    return run(r2, ["s3", "cp", `s3://${r2.bucket}/${key}`, "-"]);
}

// A stand-in for the S3 interface of the bucket, loaded before `bin/site.mjs` with `node --import`.
// It keeps the objects in the JSON file named by FAKE_S3_FILE, answers in pages of FAKE_S3_PAGE
// keys, records every delete in FAKE_S3_CALLS and takes the clock from FAKE_NOW. Nothing leaves
// the machine: the client never opens a socket.

import { appendFileSync, existsSync, readFileSync, writeFileSync } from "node:fs";

import { DeleteObjectsCommand, GetObjectCommand, ListObjectsV2Command, PutObjectCommand, S3Client } from "@aws-sdk/client-s3";

const { FAKE_S3_FILE, FAKE_S3_CALLS, FAKE_S3_PAGE = "1000", FAKE_NOW } = process.env;

// Read once, written when the process ends: a site of a thousand files is a thousand puts.
const kept = existsSync(FAKE_S3_FILE) ? JSON.parse(readFileSync(FAKE_S3_FILE, "utf8")) : {};
let changed = false;
process.on("exit", () => {
    if (changed) writeFileSync(FAKE_S3_FILE, JSON.stringify(kept));
});
const load = () => kept;
const save = () => {
    changed = true;
};
const note = (call) => appendFileSync(FAKE_S3_CALLS, `${JSON.stringify(call)}\n`);

if (FAKE_NOW) {
    const Real = Date;
    globalThis.Date = class extends Real {
        constructor(...args) {
            super(...(args.length ? args : [FAKE_NOW]));
        }
        static now() {
            return new Real(FAKE_NOW).getTime();
        }
    };
}

S3Client.prototype.send = async function send(command) {
    const objects = load();
    const input = command.input;
    note({ command: command.constructor.name, bucket: input.Bucket });
    if (command instanceof PutObjectCommand) {
        objects[input.Key] = Buffer.from(input.Body).toString("utf8");
        save();
        return {};
    }
    if (command instanceof GetObjectCommand) {
        if (!(input.Key in objects)) throw Object.assign(new Error("The specified key does not exist."), { name: "NoSuchKey" });
        return { Body: { transformToString: async () => objects[input.Key] } };
    }
    if (command instanceof ListObjectsV2Command) {
        const keys = Object.keys(objects)
            .filter((key) => key.startsWith(input.Prefix ?? ""))
            .sort();
        const from = input.ContinuationToken ? Number(input.ContinuationToken) : 0;
        const page = keys.slice(from, from + Number(FAKE_S3_PAGE));
        const more = from + page.length < keys.length;
        return {
            Contents: page.map((Key) => ({ Key })),
            IsTruncated: more,
            NextContinuationToken: more ? String(from + page.length) : undefined,
        };
    }
    if (command instanceof DeleteObjectsCommand) {
        const gone = input.Delete.Objects.map((object) => object.Key);
        note({ deleted: gone.length });
        for (const key of gone) delete objects[key];
        save();
        return {};
    }
    throw new Error(`the stand-in does not know ${command.constructor.name}`);
};

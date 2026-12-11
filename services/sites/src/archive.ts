// The archive of a published site, whose digest is the subject of one attestation: its bytes depend
// only on the paths and the contents of the files, so anyone can rebuild it from them.
import { WriteEntry, create } from "tar/core";

import type { SiteFile } from "./types.ts";

const EPOCH = new Date(0);
const OWNER = { uid: 0, gid: 0, uname: "", gname: "", mtime: EPOCH };

/** Every folder that holds a file, parents first. */
function foldersOf(paths: readonly string[]): string[] {
    const folders = new Set<string>();
    for (const path of paths) {
        const parts = path.split("/").slice(0, -1);
        for (let at = 1; at <= parts.length; at++) folders.add(parts.slice(0, at).join("/"));
    }
    return [...folders];
}

/** The archive of the files, as a stream of its bytes. */
export async function archiveOf(files: readonly SiteFile[]): Promise<ReadableStream<Uint8Array>> {
    const byPath = new Map(files.map((file) => [file.path, file]));
    const paths = [...byPath.keys(), ...foldersOf([...byPath.keys()])].toSorted();
    const entries = await Promise.all(
        paths.map(async (path) => {
            const file = byPath.get(path);
            if (!file) return new WriteEntry({ ...OWNER, path: `${path}/`, type: "Directory", mode: 0o755 });
            const body = await file.read();
            return new WriteEntry(
                { ...OWNER, path, mode: 0o644 },
                typeof body === "string" ? new TextEncoder().encode(body) : new Uint8Array(body),
            );
        }),
    );
    return create({ portable: true }, entries);
}

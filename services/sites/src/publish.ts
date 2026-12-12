// Publishing and rolling back, over a store that is the bucket of one site:
//
//   store.put(key, body, contentType)   store.get(key) -> text or null
//   store.list(prefix) -> keys          store.remove(keys)

import { cleanLinks, links } from "./hints.ts";
import { cleanHeaders, CURRENT, folderOf, isVersion, MANIFEST, VERSIONS } from "./layout.ts";
import { contentType } from "./serve.ts";
import type { SiteFile, Store } from "./types.ts";

export const KEEP = 5;
/** The files uploaded at the same time: the bucket takes them in parallel, and a site of hundreds of files is not sent one by one. */
export const UPLOADS_AT_ONCE = 16;

async function pointer(store: Store): Promise<{ version?: string } | null> {
    const text = await store.get(CURRENT);
    return text ? (JSON.parse(text) as { version?: string }) : null;
}

// The versions in the bucket, oldest first. A version is named by the time
// of its publication, so the order of the names is the order in time.
export async function versions(store: Store): Promise<string[]> {
    const found = new Set<string | undefined>();
    for (const key of await store.list(VERSIONS)) found.add(key.slice(VERSIONS.length).split("/")[0]);
    return [...found].filter(isVersion).toSorted();
}

async function point(store: Store, version: string): Promise<void> {
    const manifest = await store.get(`${folderOf(version)}/${MANIFEST}`);
    if (!manifest) throw new Error(`version ${version} is not complete in the bucket`);
    const read = JSON.parse(manifest) as { headers?: unknown; links?: unknown };
    const body = JSON.stringify({ version, headers: cleanHeaders(read.headers), links: cleanLinks(read.links) });
    await store.put(CURRENT, body, "application/json");
}

// publish: upload every file of the version, then its manifest, and only
// then move the pointer: a publication that stops midway changes nothing a
// visitor sees. Old versions are removed last, keeping the newest KEEP.
export async function publish(
    store: Store,
    { version, files, headers }: { version: string; files: SiteFile[]; headers?: unknown },
): Promise<{ version: string; removed: string[] }> {
    if (!isVersion(version)) throw new Error(`not a version name: ${version}`);
    const clean = cleanHeaders(headers);
    if (!files.some((file) => file.path === "index.html")) throw new Error("the site has no index.html");
    if ((await versions(store)).includes(version)) throw new Error(`version ${version} is already in the bucket`);
    const folder = folderOf(version);
    await uploadAll(store, folder, files);
    await store.put(`${folder}/${MANIFEST}`, JSON.stringify({ headers: clean, links: await links(files) }), "application/json");
    await point(store, version);
    return { version, removed: await prune(store) };
}

// Every file, UPLOADS_AT_ONCE at a time; the first failure stops the others from starting and is thrown.
async function uploadAll(store: Store, folder: string, files: SiteFile[]): Promise<void> {
    let next = 0;
    const worker = async (): Promise<void> => {
        while (next < files.length) {
            const file = files[next++] as SiteFile;
            await store.put(`${folder}/${file.path}`, await file.read(), contentType(file.path));
        }
    };
    const failed = { error: undefined as unknown, set: false };
    const guarded = async (): Promise<void> => {
        try {
            await worker();
        } catch (error) {
            next = files.length;
            if (!failed.set) Object.assign(failed, { error, set: true });
        }
    };
    await Promise.all(Array.from({ length: Math.min(UPLOADS_AT_ONCE, files.length) }, guarded));
    if (failed.set) throw failed.error;
}

export async function prune(store: Store, keep = KEEP): Promise<string[]> {
    const live = (await pointer(store))?.version;
    const all = await versions(store);
    const old = all.slice(0, Math.max(0, all.length - keep)).filter((version) => version !== live);
    for (const version of old) await store.remove(await store.list(`${folderOf(version)}/`));
    return old;
}

// rollback: move the pointer to a version still in the bucket; by default
// the one published before the live one.
export async function rollback(store: Store, to?: string): Promise<{ from: string | undefined; to: string }> {
    const live = (await pointer(store))?.version;
    const all = await versions(store);
    const target = to ?? (live ? all[all.indexOf(live) - 1] : undefined);
    if (!target || !all.includes(target))
        throw new Error(to ? `version ${to} is not in the bucket` : "there is no earlier version to go back to");
    await point(store, target);
    return { from: live, to: target };
}

/** The same bucket seen under a prefix of its keys: what a preview of a pull request is published with. */
export function prefixed(store: Store, prefix: string): Store {
    return {
        put: (key, body, type) => store.put(prefix + key, body, type),
        get: (key) => store.get(prefix + key),
        list: async (under) => (await store.list(prefix + under)).map((key) => key.slice(prefix.length)),
        remove: (keys) => store.remove(keys.map((key) => prefix + key)),
    };
}

// Publishing and rolling back, over a store that is the bucket of one site:
//
//   store.put(key, body, contentType)   store.get(key) -> text or null
//   store.list(prefix) -> keys          store.remove(keys)

import { cleanHeaders, CURRENT, folderOf, isVersion, MANIFEST, VERSIONS } from "./layout.js";
import { contentType } from "./serve.js";

export const KEEP = 5;

// The same bucket seen under a prefix of keys: what a preview publishes with.
/** @param {Store} store @param {string} prefix @returns {Store} */
export function prefixed(store, prefix) {
    return {
        put: (key, body, type) => store.put(prefix + key, body, type),
        get: (key) => store.get(prefix + key),
        list: async (under) => (await store.list(prefix + under)).map((key) => key.slice(prefix.length)),
        remove: (keys) => store.remove(keys.map((key) => prefix + key)),
    };
}

/** @typedef {import("./types").Store} Store */

/** @param {Store} store @returns {Promise<{ version?: string } | null>} */
async function pointer(store) {
    const text = await store.get(CURRENT);
    return text ? JSON.parse(text) : null;
}

// The versions in the bucket, oldest first. A version is named by the time
// of its publication, so the order of the names is the order in time.
/** @param {Store} store */
export async function versions(store) {
    const found = new Set();
    for (const key of await store.list(VERSIONS)) found.add(key.slice(VERSIONS.length).split("/")[0]);
    return [...found].filter(isVersion).sort();
}

/** @param {Store} store @param {string} version */
async function point(store, version) {
    const manifest = await store.get(`${folderOf(version)}/${MANIFEST}`);
    if (!manifest) throw new Error(`version ${version} is not complete in the bucket`);
    const body = JSON.stringify({ version, headers: cleanHeaders(JSON.parse(manifest).headers) });
    await store.put(CURRENT, body, "application/json");
}

// publish: upload every file of the version, then its manifest, and only
// then move the pointer: a publication that stops midway changes nothing a
// visitor sees. Old versions are removed last, keeping the newest KEEP.
/** @param {Store} store @param {{ version: string, files: import("./types").SiteFile[], headers?: unknown }} site */
export async function publish(store, { version, files, headers }) {
    if (!isVersion(version)) throw new Error(`not a version name: ${version}`);
    const clean = cleanHeaders(headers);
    if (!files.some((file) => file.path === "index.html")) throw new Error("the site has no index.html");
    if ((await versions(store)).includes(version)) throw new Error(`version ${version} is already in the bucket`);
    const folder = folderOf(version);
    for (const file of files) await store.put(`${folder}/${file.path}`, await file.read(), contentType(file.path));
    await store.put(`${folder}/${MANIFEST}`, JSON.stringify({ headers: clean }), "application/json");
    await point(store, version);
    return { version, removed: await prune(store) };
}

/** @param {Store} store @param {number} [keep] */
export async function prune(store, keep = KEEP) {
    const live = (await pointer(store))?.version;
    const all = await versions(store);
    const old = all.slice(0, Math.max(0, all.length - keep)).filter((version) => version !== live);
    for (const version of old) await store.remove(await store.list(`${folderOf(version)}/`));
    return old;
}

// rollback: move the pointer to a version still in the bucket; by default
// the one published before the live one.
/** @param {Store} store @param {string} [to] */
export async function rollback(store, to) {
    const live = (await pointer(store))?.version;
    const all = await versions(store);
    const target = to ?? (live ? all[all.indexOf(live) - 1] : undefined);
    if (!target || !all.includes(target))
        throw new Error(to ? `version ${to} is not in the bucket` : "there is no earlier version to go back to");
    await point(store, target);
    return { from: live, to: target };
}

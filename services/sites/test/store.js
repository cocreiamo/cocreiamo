// The bucket of a site, as the publishing code sees it, over the binding
// the tests are given: the same contract bin/site.mjs fills with the S3 API.
/** @param {R2Bucket} bucket @returns {import("../src/types").Store} */
export function storeOf(bucket) {
    return {
        /** @param {string} key @param {string | Uint8Array} body @param {string} type */
        async put(key, body, type) {
            await bucket.put(key, body, { httpMetadata: { contentType: type } });
        },
        /** @param {string} key */
        async get(key) {
            const object = await bucket.get(key);
            return object ? object.text() : null;
        },
        /** @param {string} prefix */
        async list(prefix) {
            /** @type {string[]} */
            const keys = [];
            /** @type {string | undefined} */
            let cursor;
            do {
                const page = await bucket.list({ prefix, cursor });
                for (const object of page.objects) keys.push(object.key);
                cursor = page.truncated ? page.cursor : undefined;
            } while (cursor);
            return keys;
        },
        /** @param {string[]} keys */
        async remove(keys) {
            if (keys.length) await bucket.delete(keys);
        },
    };
}

/** @param {Record<string, string>} pages */
export const filesOf = (pages) => Object.entries(pages).map(([path, text]) => ({ path, read: async () => text }));

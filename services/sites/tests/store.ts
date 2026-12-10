// The bucket of a site, as the publishing code sees it, over the binding
// the tests are given: the same contract bin/site.ts fills with the S3 API.
import type { SiteFile, Store } from "../src/types.ts";

export function storeOf(bucket: R2Bucket): Store {
    return {
        async put(key: string, body: string | Uint8Array, type: string) {
            await bucket.put(key, body, { httpMetadata: { contentType: type } });
        },
        async get(key: string) {
            const object = await bucket.get(key);
            return object ? object.text() : null;
        },
        async list(prefix: string) {
            const keys: string[] = [];
            let cursor: string | undefined;
            do {
                const page = await bucket.list({ prefix, cursor });
                for (const object of page.objects) keys.push(object.key);
                cursor = page.truncated ? page.cursor : undefined;
            } while (cursor);
            return keys;
        },
        async remove(keys: string[]) {
            if (keys.length) await bucket.delete(keys);
        },
    };
}

export const filesOf = (pages: Record<string, string>): SiteFile[] =>
    Object.entries(pages).map(([path, text]) => ({ path, read: async () => text }));

// The public URLs the ZAP baseline scans: the audience of each Worker's wrangler.jsonc, and the URLs of
// the sites in ZAP_SITE_URLS (separated by spaces, set by the platform), so that no hostname of a tenant
// is written in the repository. A URL that is not https with a plain host and path is refused.
import { existsSync, readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";

import { parse as parseJsonc } from "jsonc-parser";

const URL_FORM = /^https:\/\/[A-Za-z0-9.-]+(\/[A-Za-z0-9._~/-]*)?$/;

interface WranglerAudience {
    readonly vars?: { readonly AUDIENCE?: unknown };
}

/** The AUDIENCE of the Workers of `root/services/*`, read as JSONC (a comment holds no audience). */
export function workerAudiences(root: string): string[] {
    const services = join(root, "services");
    if (!existsSync(services)) return [];
    const found: string[] = [];
    for (const folder of readdirSync(services).toSorted()) {
        const file = join(services, folder, "wrangler.jsonc");
        if (!existsSync(file)) continue;
        const config = parseJsonc(readFileSync(file, "utf8")) as
            WranglerAudience | undefined;
        const audience = config?.vars?.AUDIENCE;
        if (typeof audience === "string") found.push(audience);
    }
    return found;
}

/** The sorted unique targets, or the first URL refused. */
export function targets(
    audiences: readonly string[],
    sites: string,
): { targets: string[] } | { refused: string } {
    const urls = [
        ...new Set([...audiences, ...sites.split(/\s+/)].filter(Boolean)),
    ].toSorted();
    for (const url of urls) if (!URL_FORM.test(url)) return { refused: url };
    return { targets: urls };
}

// The public URLs the ZAP baseline scans: the audience of each Worker (a fact of services/workers.cue), and
// the URLs of the sites in ZAP_SITE_URLS, set by the platform so that no hostname of a tenant is written here.
import { FileError } from "../../../shared/core/src/index.ts";

import { platform } from "./generated/workers.ts";
import { outputLine } from "./output.ts";

const allowed = /^https:\/\/[A-Za-z0-9.-]+(\/[A-Za-z0-9._~/-]*)?$/;

/** The sorted, unique URLs; a URL that is not https with a plain host and path is refused. */
export function scanTargets(
    siteUrls: string | undefined,
    audiences: readonly string[] = platform.audiences,
): string[] {
    const urls = [
        ...audiences,
        ...(siteUrls ?? "").split(/\s+/).filter((url) => url !== ""),
    ];
    for (const url of urls) {
        if (!allowed.test(url))
            throw new FileError(
                "ZAP_SITE_URLS",
                url,
                "is not an https URL with a plain host and path",
            );
    }
    return [...new Set(urls)].toSorted();
}

export function targetsOutput(siteUrls: string | undefined): string {
    return outputLine("targets", JSON.stringify(scanTargets(siteUrls)));
}

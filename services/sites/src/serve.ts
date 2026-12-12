// Serves one version of one site from a bucket. Nothing here knows which
// site a request is for: the caller resolves that and passes the folder.

import mime from "mime";

const SECURITY_HEADERS = {
    "Strict-Transport-Security": "max-age=63072000; includeSubDomains",
    "Referrer-Policy": "strict-origin-when-cross-origin",
    "Permissions-Policy": "camera=(), microphone=(), geolocation=()",
    "X-Content-Type-Options": "nosniff",
    "Cross-Origin-Opener-Policy": "same-origin",
};

const HASHED = /[-.][0-9a-f]{8,}\.(?:js|mjs|css|woff2?|png|jpe?g|webp|avif|gif|svg|ico)$/i;

function extension(path: string): string {
    const name = path.slice(path.lastIndexOf("/") + 1);
    const dot = name.lastIndexOf(".");
    return dot > 0 ? name.slice(dot + 1).toLowerCase() : "";
}

const TEXT = /^(?:text\/|application\/(?:json|xml|javascript|manifest\+json)|image\/svg\+xml)/;

export function contentType(path: string): string {
    const type = mime.getType(path) ?? "application/octet-stream";
    return TEXT.test(type) && type !== "image/svg+xml" ? `${type}; charset=utf-8` : type;
}

export function cacheControl(path: string): string {
    if (extension(path) === "html") return "no-cache";
    return HASHED.test(path) ? "public, max-age=31536000, immutable" : "public, max-age=300";
}

// The path of the file a URL path asks for, or where to redirect, or null
// when the path must not be served at all.
export function resolve(pathname: string): { file: string } | { redirect: string } | null {
    let path: string;
    try {
        path = decodeURIComponent(pathname);
    } catch {
        return null;
    }
    // An empty segment is never a path of the site, and a redirect that began with two slashes would name another host.
    if (!path.startsWith("/") || path.includes("//") || path.includes("\0") || path.includes("\\")) return null;
    const parts = path.split("/").slice(1);
    // A hidden file of the build (for example its configuration) is never public,
    // except what the web expects under /.well-known/.
    if (parts.some((part, at) => part === ".." || part === "." || (part.startsWith(".") && !(at === 0 && part === ".well-known")))) {
        return null;
    }
    if (parts.some((part) => part.startsWith("_") && part !== "_pagefind")) return null;
    if (path.endsWith("/")) return { file: `${path.slice(1)}index.html` };
    if (extension(path) === "") return { redirect: `${path}/` };
    return { file: path.slice(1) };
}

function headers(file: string, object: { httpEtag?: string } | null, extra: Record<string, string>): Headers {
    const out = new Headers({ ...SECURITY_HEADERS, ...extra });
    out.set("Content-Type", contentType(file));
    out.set("Cache-Control", cacheControl(file));
    if (object?.httpEtag) out.set("ETag", object.httpEtag);
    return out;
}

async function notFound(bucket: R2Bucket, folder: string, extra: Record<string, string>, head: boolean): Promise<Response> {
    const page = await bucket.get(`${folder}/404.html`);
    const out = headers("404.html", null, extra);
    if (!page) {
        out.set("Content-Type", "text/plain; charset=utf-8");
        return new Response(head ? null : "Not found\n", { status: 404, headers: out });
    }
    return new Response(head ? null : page.body, { status: 404, headers: out });
}

// serve(request, { bucket, folder, headers }): the response for one request.
// `folder` is the folder of the version that is live; `headers` are the
// headers this site adds to the common ones (its Content-Security-Policy).
export async function serve(
    request: Request,
    {
        bucket,
        folder,
        headers: extra = {},
        links = {},
    }: { bucket: R2Bucket; folder: string; headers?: Record<string, string>; links?: Record<string, string> },
): Promise<Response> {
    if (request.method !== "GET" && request.method !== "HEAD") {
        return new Response("Method not allowed\n", { status: 405, headers: { Allow: "GET, HEAD", ...SECURITY_HEADERS } });
    }
    const head = request.method === "HEAD";
    const url = new URL(request.url);
    const target = resolve(url.pathname);
    if (!target) return notFound(bucket, folder, extra, head);
    if ("redirect" in target) {
        // Only when the folder has a page: otherwise the redirect would lead to a 404.
        const exists = await bucket.head(`${folder}${target.redirect}index.html`);
        if (!exists) return notFound(bucket, folder, extra, head);
        return new Response(null, { status: 308, headers: { Location: `${target.redirect}${url.search}`, ...SECURITY_HEADERS } });
    }
    const key = `${folder}/${target.file}`;
    const object = await bucket.get(key, { onlyIf: request.headers });
    if (!object) return notFound(bucket, folder, extra, head);
    const out = headers(target.file, object, extra);
    const link = links[target.file];
    if (link) out.set("Link", link);
    // The bucket answers without a body when the browser already has this version.
    if (!("body" in object)) return new Response(null, { status: 304, headers: out });
    return new Response(head ? null : object.body, { status: 200, headers: out });
}

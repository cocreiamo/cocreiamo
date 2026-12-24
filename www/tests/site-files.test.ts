// What the built site holds beside its pages: the files the web expects (security.txt, robots,
// sitemap, 404), and the pairing of every page with its Italian or English twin. Run after the
// build, like the other tests of this folder.

import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { basename, join, relative } from "node:path";
import test from "node:test";

const site = "_site";
const text = (path: string): string => readFileSync(path, "utf8");
const DAY = 86_400_000;
const origin = () => JSON.parse(text("src/_data/site.json")).url;

function files(dir: string): string[] {
    return readdirSync(dir).flatMap((name) => {
        const path = join(dir, name);
        return statSync(path).isDirectory() ? files(path) : [path];
    });
}

const htmlPages = () =>
    files(site).filter((path: string) => path.endsWith(".html"));

// ---- security.txt -----------------------------------------------------------------------------

/** The days between `now` and the Expires line of a security.txt, or NaN when it has none. */
export function daysToExpiry(securityTxt: string, now: number): number {
    const line = /^Expires: (.+)$/m.exec(securityTxt);
    return line?.[1] ? (Date.parse(line[1]) - now) / DAY : Number.NaN;
}

test("security.txt does not expire within sixty days (RFC 9116 asks for a renewal before it lapses)", () => {
    const body = text(join(site, ".well-known", "security.txt"));
    const days = daysToExpiry(body, Date.now());
    assert.ok(
        days > 60,
        `security.txt expires in ${Math.floor(days)} days: renew the Expires line of src/security.njk`,
    );
});

test("security.txt does not expire within sixty days detects a lapsed or missing date", () => {
    const now = Date.parse("2026-12-04T00:00:00Z");
    assert.ok(daysToExpiry("Expires: 2027-10-31T23:59:59.000Z\n", now) > 60);
    assert.ok(daysToExpiry("Expires: 2027-01-15T00:00:00.000Z\n", now) < 60);
    assert.ok(daysToExpiry("Expires: 2026-01-01T00:00:00.000Z\n", now) < 0);
    assert.ok(Number.isNaN(daysToExpiry("Contact: mailto:a@b.example\n", now)));
});

test("security.txt names a contact and its own canonical address", () => {
    const body = text(join(site, ".well-known", "security.txt"));
    assert.match(body, /^Contact: mailto:security@cocreiamo\.com$/m, "reports go to the address that is made for them");
    assert.match(
        body,
        /^Canonical: https:\/\/\S+\/\.well-known\/security\.txt$/m,
    );
});

/** The address that the Policy line of a security.txt names, or undefined when it has none. */
export function policyOf(securityTxt: string): string | undefined {
    return /^Policy: (\S+)$/m.exec(securityTxt)?.[1];
}

/** The built file of a page of this site, from its address. */
const builtPage = (address: string): string =>
    join(site, new URL(address).pathname, "index.html");

test("security.txt names the policy, a page of this site that exists in both languages", () => {
    const policy = policyOf(text(join(site, ".well-known", "security.txt")));
    assert.ok(policy, "security.txt has a Policy line");
    assert.ok(
        policy.startsWith(`${origin()}/`),
        `${policy} is a page of this site`,
    );
    assert.ok(existsSync(builtPage(policy)), `${policy} is built`);
    const page = text(builtPage(policy));
    assert.match(page, /<html lang="en"/);
    const twin = /<link rel="alternate" hreflang="it" href="([^"]+)"/.exec(
        page,
    )?.[1];
    assert.ok(twin, "the policy names its Italian twin");
    assert.ok(existsSync(builtPage(twin)), `${twin} is built`);
    assert.match(text(builtPage(twin)), /<html lang="it"/);
});

test("the policy that security.txt names is in the sitemap, in both languages", () => {
    const policy = policyOf(text(join(site, ".well-known", "security.txt")));
    assert.ok(policy, "security.txt has a Policy line");
    const twin = /<link rel="alternate" hreflang="it" href="([^"]+)"/.exec(
        text(builtPage(policy)),
    )?.[1];
    const sitemap = text(join(site, "sitemap.xml"));
    for (const address of [policy, twin])
        assert.ok(
            sitemap.includes(`<loc>${address}</loc>`),
            `${address} is in the sitemap`,
        );
});

test("the Policy line of a security.txt is found, and its absence too", () => {
    assert.equal(
        policyOf("Contact: mailto:a@b.example\nPolicy: https://b.example/p/\n"),
        "https://b.example/p/",
    );
    assert.equal(policyOf("Contact: mailto:a@b.example\n"), undefined);
    assert.equal(policyOf("# Policy: https://b.example/p/\n"), undefined);
});

// ---- robots, sitemap, 404 -----------------------------------------------------------------------

test("robots.txt names the sitemap of the site", () => {
    assert.match(
        text(join(site, "robots.txt")),
        new RegExp(`^Sitemap: ${origin()}/sitemap\\.xml$`, "m"),
    );
});

/** Faults of a sitemap: a page listed twice, a page missing, an address that is no page. */
export function sitemapFaults(listed: string[], pages: string[]): string[] {
    const faults: string[] = [];
    if (new Set(listed).size !== listed.length)
        faults.push("a page is listed twice");
    for (const page of pages)
        if (!listed.includes(page)) faults.push(`${page} is not listed`);
    for (const address of listed)
        if (!pages.includes(address)) faults.push(`${address} is no page`);
    return faults;
}

test("the sitemap lists every page once and nothing that is not a page", () => {
    const listed = [
        ...text(join(site, "sitemap.xml")).matchAll(/<loc>(.+?)<\/loc>/g),
    ].map((match) => match[1] ?? "");
    const urls = htmlPages()
        .filter((path) => basename(path) !== "404.html")
        .map(
            (path) =>
                `${origin()}/${relative(site, path).replace(/index\.html$/, "")}`,
        );
    assert.ok(urls.length > 1);
    assert.deepEqual(sitemapFaults(listed, urls), []);
});

test("the sitemap check detects a page left out, a page twice and an address that is no page", () => {
    assert.deepEqual(sitemapFaults(["a", "b"], ["a", "b"]), []);
    assert.deepEqual(sitemapFaults(["a"], ["a", "b"]), ["b is not listed"]);
    assert.deepEqual(sitemapFaults(["a", "a"], ["a"]), [
        "a page is listed twice",
    ]);
    assert.deepEqual(sitemapFaults(["a", "z"], ["a"]), ["z is no page"]);
});

test("the page the Worker serves for a missing path exists and says so", () => {
    assert.ok(existsSync(join(site, "404.html")));
    assert.match(text(join(site, "404.html")), /<html lang="en"/);
});

// ---- the two languages ----------------------------------------------------------------------------

/** The pages of the source with the address each is built to and the `alt` it declares. */
interface Page {
    path: string;
    url: string;
    alt: string | undefined;
    italian: boolean;
}

function sources(): Page[] {
    const pages: Page[] = [];
    for (const path of files("src").filter(
        (file) => /\.(md|njk)$/.test(file) && !file.startsWith("src/_"),
    )) {
        const front = /^---\n([\s\S]*?)\n---/.exec(text(path))?.[1];
        if (
            front === undefined ||
            /^eleventyExcludeFromCollections: true$/m.test(front)
        )
            continue;
        const permalink = /^permalink: (\S+)$/m.exec(front)?.[1];
        const alt = /^alt: (\S+)$/m.exec(front)?.[1];
        const rel = relative("src", path).replace(/\.(md|njk)$/, "");
        const url =
            permalink ??
            `/${rel.replace(/(^|\/)index$/, "$1")}${rel.endsWith("index") ? "" : "/"}`;
        pages.push({
            path,
            url: url.replace(/\/\/+/g, "/"),
            alt,
            italian: path.startsWith(join("src", "it") + "/"),
        });
    }
    return pages;
}

/** Faults of a set of pages: every page names a twin, and the twin names it back. */
export function twinFaults(pages: Page[]): string[] {
    const byUrl = new Map(pages.map((page) => [page.url, page] as const));
    const faults: string[] = [];
    for (const page of pages) {
        if (!page.alt) faults.push(`${page.path} names no twin`);
        else if (!byUrl.has(page.alt))
            faults.push(`${page.path}: its twin ${page.alt} does not exist`);
        else if (byUrl.get(page.alt)?.alt !== page.url)
            faults.push(`${page.path}: its twin does not name it back`);
        else if (byUrl.get(page.alt)?.italian === page.italian)
            faults.push(`${page.path}: its twin is in the same language`);
    }
    return faults;
}

test("every page has a twin in the other language, and the twin names it back", () => {
    const pages = sources();
    assert.ok(
        pages.some((page) => page.italian) &&
            pages.some((page) => !page.italian),
    );
    assert.deepEqual(twinFaults(pages), []);
});

test("every page has a twin detects a page without one, a one-way pairing and a same-language pairing", () => {
    const en = { path: "a", url: "/a/", alt: "/it/a/", italian: false };
    const it = { path: "b", url: "/it/a/", alt: "/a/", italian: true };
    assert.deepEqual(twinFaults([en, it]), []);
    assert.ok(twinFaults([{ ...en, alt: undefined }, it]).length > 0);
    assert.ok(twinFaults([en, { ...it, alt: "/other/" }]).length > 0);
    assert.ok(twinFaults([en, { ...it, italian: false }]).length > 0);
    assert.ok(twinFaults([en]).length > 0);
});

test("every built page declares its language, and an Italian page sits under /it/", () => {
    for (const path of htmlPages()) {
        const italian = relative(site, path).startsWith("it/");
        const lang = /<html lang="(\w+)"/.exec(text(path))?.[1];
        assert.equal(lang, italian ? "it" : "en", path);
    }
});

test("the legal pages exist in both languages", () => {
    const legal = [
        "whistleblowing",
        "legal-notice",
        "accessibility",
        "security-policy",
    ];
    const italian = [
        "whistleblowing",
        "note-legali",
        "accessibilita",
        "security-policy",
    ];
    for (const slug of legal)
        assert.ok(existsSync(join(site, slug, "index.html")), slug);
    for (const slug of italian)
        assert.ok(existsSync(join(site, "it", slug, "index.html")), slug);
});

// ---- what the build writes -------------------------------------------------------------------------

test("the stylesheet is built and not committed", () => {
    // The test reads the ignore list, not the index of git: it runs in a copy of the folder that has no history.
    const ignored = text(".gitignore").split("\n");
    assert.ok(
        ignored.includes("src/assets/css/site.css"),
        "the .gitignore of the site lists the stylesheet",
    );
});

test("the stylesheet link names a hash that changes with the stylesheet", () => {
    const page = text(join(site, "index.html"));
    const hash = /assets\/css\/site\.css\?v=([0-9a-f]{8})/.exec(page)?.[1];
    assert.ok(hash, "the page links the stylesheet with its hash");
    assert.equal(
        createHash("sha256")
            .update(readFileSync("src/assets/css/site.css"))
            .digest("hex")
            .slice(0, 8),
        hash,
    );
});

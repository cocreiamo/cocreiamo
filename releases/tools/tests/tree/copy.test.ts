import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { expect, test } from "vitest";

import { parseRoutes, release } from "../../src/copy.ts";
import type { Registry } from "../../src/copy.ts";

const ROUTES = parseRoutes(
    readFileSync(resolve(import.meta.dirname, "../../../routes"), "utf8"),
);
const MANIFEST = Buffer.from('{"schemaVersion":2,"layers":[]}');
const OTHER = Buffer.from('{"schemaVersion":2,"layers":["x"]}');
const DIGEST = `sha256:${createHash("sha256").update(MANIFEST).digest("hex")}`;
const SOURCE = `ghcr.io/cocreiamo/anima-candidates/server@${DIGEST}`;
const TARGET = "ghcr.io/cocreiamo/anima:1.2.3";
const UNKNOWN = "Error: reading manifest 1.2.3: manifest unknown\n";

/** A registry of one tag: what it holds, what it answers with, and what a copy leaves. */
class Stand implements Registry {
    calls: string[] = [];
    holds: Buffer;
    errors: string;
    after: Buffer | undefined;
    constructor(holds: Buffer = Buffer.alloc(0), errors = "", after?: Buffer) {
        this.holds = holds;
        this.errors = errors;
        this.after = after;
    }
    inspectRaw(image: string) {
        this.calls.push(`inspect ${image}`);
        return { manifest: this.holds, errors: this.errors };
    }
    copy(source: string, target: string) {
        this.calls.push(
            `copy --all --preserve-digests docker://${source} docker://${target}`,
        );
        this.errors = "";
        if (this.after !== undefined) this.holds = this.after;
    }
    copies() {
        return this.calls.filter((call) => call.startsWith("copy"));
    }
}

test("test_a_copy_that_reads_back_the_asked_digest_is_published", () => {
    const registry = new Stand(Buffer.alloc(0), UNKNOWN, MANIFEST);
    const result = release(SOURCE, TARGET, ROUTES, registry);
    expect(result.code).toBe(0);
    expect(result.out).toEqual([`published: the tag holds ${DIGEST}`]);
    expect(registry.copies()).toEqual([
        `copy --all --preserve-digests docker://${SOURCE} docker://${TARGET}`,
    ]);
});

test("test_a_copy_that_leaves_another_image_fails_the_read_back", () => {
    const result = release(
        SOURCE,
        TARGET,
        ROUTES,
        new Stand(Buffer.alloc(0), UNKNOWN, OTHER),
    );
    expect(result.code).toBe(1);
    expect(result.err.join("\n")).toContain(
        "the tag does not hold the image that was asked for",
    );
});

test("test_a_tag_that_holds_the_same_image_is_left_alone", () => {
    const registry = new Stand(MANIFEST);
    const result = release(SOURCE, TARGET, ROUTES, registry);
    expect(result.code).toBe(0);
    expect(result.out.join("\n")).toContain("nothing to do");
    expect(registry.copies()).toEqual([]);
});

test("test_a_tag_is_never_moved_to_another_image", () => {
    const registry = new Stand(OTHER);
    const result = release(SOURCE, TARGET, ROUTES, registry);
    expect(result.code).toBe(1);
    expect(result.err.join("\n")).toContain(
        "the tag exists and holds another image",
    );
    expect(registry.copies()).toEqual([]);
});

test.each([
    "Error: denied: requested access to the resource is denied\n",
    "Error: unauthorized: authentication required\n",
    "Error: dial tcp: i/o timeout\n",
])(
    "test_a_tag_that_cannot_be_read_is_not_taken_for_a_missing_one %#",
    (message) => {
        const registry = new Stand(Buffer.alloc(0), message);
        const result = release(SOURCE, TARGET, ROUTES, registry);
        expect(result.code).toBe(1);
        expect(result.err.join("\n")).toContain(
            "cannot tell what the tag holds",
        );
        expect(registry.copies()).toEqual([]);
    },
);

test.each([
    "ghcr.io/cocreiamo/anima-candidates/server:latest",
    `ghcr.io/other/anima-candidates/server@${DIGEST}`,
    `docker.io/cocreiamo/anima-candidates/server@${DIGEST}`,
    "ghcr.io/cocreiamo/anima-candidates/server@sha256:abc",
    `ghcr.io/cocreiamo/anima-candidates/server@${DIGEST.toUpperCase()}`,
])(
    "test_a_source_that_is_not_an_organization_image_by_digest_is_refused %#",
    (source) => {
        const registry = new Stand(MANIFEST);
        const result = release(source, TARGET, ROUTES, registry);
        expect(result.code).toBe(2);
        expect(result.err.join("\n")).toContain(
            "the source is not an image of the organization named by digest",
        );
        expect(registry.calls).toEqual([]);
    },
);

test.each([
    `ghcr.io/cocreiamo/anima@${DIGEST}`,
    "ghcr.io/cocreiamo/anima",
    "ghcr.io/other/anima:1.2.3",
    "ghcr.io/cocreiamo/anima:-bad",
    `ghcr.io/cocreiamo/anima:${"a".repeat(129)}`,
])(
    "test_a_target_that_is_not_an_organization_image_with_a_tag_is_refused %#",
    (target) => {
        const registry = new Stand(MANIFEST);
        const result = release(SOURCE, target, ROUTES, registry);
        expect(result.code).toBe(2);
        expect(result.err.join("\n")).toContain(
            "the target is not an image of the organization with a tag",
        );
        expect(registry.calls).toEqual([]);
    },
);

test("test_every_declared_route_is_allowed", () => {
    expect(ROUTES.length).toBeGreaterThan(0);
    for (const route of ROUTES) {
        const source = `ghcr.io/cocreiamo/${route.from}/server@${DIGEST}`;
        const result = release(
            source,
            `ghcr.io/cocreiamo/${route.to}:1.0.0`,
            ROUTES,
            new Stand(MANIFEST),
        );
        expect(result.code, route.from).toBe(0);
    }
});

test.each([
    [
        `ghcr.io/cocreiamo/anima/server@${DIGEST}`,
        "ghcr.io/cocreiamo/anima-candidates:1",
    ],
    [SOURCE, "ghcr.io/cocreiamo/other:1.2.3"],
    [`ghcr.io/cocreiamo/anima-candidates-x/server@${DIGEST}`, TARGET],
    [`ghcr.io/cocreiamo/anima-candidates@${DIGEST}`, TARGET],
    [SOURCE, "ghcr.io/cocreiamo/anima/extra:1.2.3"],
])("test_a_pair_that_is_not_declared_is_refused %#", (source, target) => {
    const registry = new Stand(MANIFEST);
    const result = release(source, target, ROUTES, registry);
    expect(result.code).toBe(2);
    expect(result.err.join("\n")).toContain(
        "may not be released under this package",
    );
    expect(registry.calls).toEqual([]);
});

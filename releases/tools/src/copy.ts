// The release copy: the only gate between a candidate image and a public package. A request names
// an image by digest and the tag it is released under; the tag comes to hold exactly that image, and
// a tag that exists is never moved. The registry is a parameter, so a test feeds the gate a stand-in
// that records what was written.
import { createHash } from "node:crypto";

const IMAGE = String.raw`ghcr\.io/cocreiamo/[a-z0-9]+([._/-][a-z0-9]+)*`;
const SOURCE = new RegExp(`^${IMAGE}@sha256:[0-9a-f]{64}$`);
const TARGET = new RegExp(`^${IMAGE}:[A-Za-z0-9][A-Za-z0-9._-]{0,127}$`);
const PREFIX = "ghcr.io/cocreiamo/";

export interface Route {
    readonly from: string;
    readonly to: string;
}

/** What `skopeo` is asked: the raw manifest of a tag, with what it said on its error output, and a copy. */
export interface Registry {
    inspectRaw(image: string): { manifest: Uint8Array; errors: string };
    copy(source: string, target: string): void;
}

export interface Outcome {
    /** 0 published or nothing to do, 1 refused by the state of the tag, 2 refused as a request. */
    readonly code: 0 | 1 | 2;
    readonly out: readonly string[];
    readonly err: readonly string[];
}

/** The pairs of `routes`: one per line, `#` begins a comment. */
export function parseRoutes(text: string): Route[] {
    return text
        .split("\n")
        .map((line) => line.trim().split(/\s+/))
        .filter(
            ([first]) =>
                first !== undefined && first !== "" && !first.startsWith("#"),
        )
        .map(([from, to]) => ({ from: from ?? "", to: to ?? "" }));
}

/** The reasons a request is refused before the registry is read; none when it is allowed. */
export function refusal(
    source: string,
    target: string,
    routes: readonly Route[],
): string | undefined {
    if (!SOURCE.test(source))
        return "refused: the source is not an image of the organization named by digest";
    if (!TARGET.test(target))
        return "refused: the target is not an image of the organization with a tag";
    const sourceName = source.slice(0, source.lastIndexOf("@"));
    const targetName = target.slice(0, target.lastIndexOf(":"));
    const allowed = routes.some(
        (route) =>
            sourceName.startsWith(`${PREFIX}${route.from}/`) &&
            targetName === `${PREFIX}${route.to}`,
    );
    return allowed
        ? undefined
        : "refused: this namespace of candidates may not be released under this package";
}

/** The digest of a tag is the hash of its manifest as the registry stores it. */
function held(
    registry: Registry,
    image: string,
): { digest: string; errors: string } {
    const { manifest, errors } = registry.inspectRaw(image);
    return {
        digest: createHash("sha256").update(manifest).digest("hex"),
        errors,
    };
}

export function release(
    source: string,
    target: string,
    routes: readonly Route[],
    registry: Registry,
): Outcome {
    const refused = refusal(source, target, routes);
    if (refused !== undefined) return { code: 2, out: [], err: [refused] };
    const wanted = source.slice(source.lastIndexOf("@") + 1);
    const now = held(registry, target);
    if (now.errors === "") {
        if (`sha256:${now.digest}` === wanted)
            return {
                code: 0,
                out: ["nothing to do: the tag already holds this image"],
                err: [],
            };
        return {
            code: 1,
            out: [],
            err: ["refused: the tag exists and holds another image"],
        };
    }
    if (!/manifest unknown|name unknown/i.test(now.errors)) {
        const why = [
            ...now.errors.matchAll(
                /(denied|unauthorized|unknown|timeout|error)[^"]{0,120}/gi,
            ),
        ]
            .slice(0, 3)
            .map((match) => match[0]);
        return {
            code: 1,
            out: [],
            err: ["refused: cannot tell what the tag holds", ...why],
        };
    }
    registry.copy(source, target);
    if (`sha256:${held(registry, target).digest}` !== wanted)
        return {
            code: 1,
            out: [],
            err: ["failed: the tag does not hold the image that was asked for"],
        };
    return { code: 0, out: [`published: the tag holds ${wanted}`], err: [] };
}

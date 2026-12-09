// The shapes shared by the Worker and its tests. The settings of the Worker
// (`Env`) are generated from wrangler.jsonc by `npm run types`.

/**
 * A site of the platform's list, as the metadata of its key: the repository
 * whose publication may configure it, the binding of its bucket, and whether
 * it is watched.
 */
export interface Site {
    repository: string;
    binding?: string;
    status: boolean;
}

/** How a site is watched. */
export interface Watch {
    host: string;
    name: string;
    paths: string[];
    expect: number;
}

/** One address to check. */
export interface Check {
    host: string;
    path: string;
    expect: number;
}

/** What one check found. */
export interface Result {
    up: boolean;
    statusCode: number | null;
    reason: string | null;
}

/** A change of state, as stored. */
export interface Event {
    path: string;
    up: number;
    at: number;
    status_code: number | null;
    reason: string | null;
}

/** A time an address was down; `end` is null while it still is. */
export interface Interval {
    start: number;
    end: number | null;
    reason: string | null;
    statusCode: number | null;
}

/** What the page of one site shows. */
export interface Status {
    host: string;
    name: string;
    overall: "up" | "partial" | "down" | "unknown" | "stale";
    checkedAt: number | null;
    paths: {
        path: string;
        up: boolean | null;
        since: number | null;
        days: { day: string; percent: number | null; down: number }[];
    }[];
    incidents: (Interval & { path: string })[];
}

/** Gives the key that verifies a token: the hosting platform's, or the tests' own. */
export type Keys = import("jose").JWTVerifyGetKey;

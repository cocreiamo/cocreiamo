import { describe, expect, test } from "vitest";

import {
    askOnce,
    isStatusDocument,
    parseWorker,
    smoke,
    type Ask,
    type Reply,
} from "../src/worker.ts";

const reply = (
    status: number,
    body: string,
    contentType = "application/json",
): Reply => ({ status, body, contentType });
const never = (): Promise<void> => Promise.resolve();

const cache: Ask = (url, method) =>
    Promise.resolve(
        url.endsWith("/credentials") && method === "POST"
            ? reply(401, '{"reason":"ERR_TOKEN_MISSING"}')
            : reply(404, '{"error":"not_found"}'),
    );

test("accepts the answers a build-cache Worker gives, to the two questions", async () => {
    expect(await askOnce("build-cache", cache)).toBe(true);
});

describe("the smoke test of a Worker", () => {
    test("rejects a build-cache Worker that answers the credential question with a success (the companion)", async () => {
        expect(
            await askOnce("build-cache", () =>
                Promise.resolve(reply(200, "{}")),
            ),
        ).toBe(false);
    });

    test("accepts a sites Worker that serves HTML, and refuses one that serves something else", async () => {
        expect(
            await askOnce("sites", () =>
                Promise.resolve(
                    reply(
                        200,
                        "<!doctype html><HTML>",
                        "text/html; charset=utf-8",
                    ),
                ),
            ),
        ).toBe(true);
        expect(
            await askOnce("sites", () =>
                Promise.resolve(reply(200, "<html>", "text/plain")),
            ),
        ).toBe(false);
    });

    test("accepts the status document of the platform and refuses another host", async () => {
        expect(isStatusDocument('{"host":"cocreiamo.com","paths":[]}')).toBe(
            true,
        );
        expect(isStatusDocument('{"host":"other.example","paths":[]}')).toBe(
            false,
        );
        expect(isStatusDocument("not json")).toBe(false);
    });

    test("tries again, and stops at the first good answer", async () => {
        let calls = 0;
        const log: string[] = [];
        const flaky: Ask = () =>
            Promise.resolve(
                ++calls < 3
                    ? reply(503, "")
                    : reply(200, '{"host":"cocreiamo.com","paths":[]}'),
            );
        expect(
            await smoke("status", flaky, never, (line) => log.push(line)),
        ).toBe(true);
        expect(calls).toBe(3);
        expect(log.filter((line) => line.startsWith("Attempt"))).toHaveLength(
            2,
        );
    });

    test("fails after six attempts, naming the error (the companion)", async () => {
        const log: string[] = [];
        let calls = 0;
        const down: Ask = () =>
            Promise.reject(new Error(`down ${String(++calls)}`));
        expect(
            await smoke("status", down, never, (line) => log.push(line)),
        ).toBe(false);
        expect(calls).toBe(6);
        expect(log.at(-1)).toMatch(
            /^::error::The Worker does not answer as expected/,
        );
    });
});

describe("the smoke test of the Backstage Worker", () => {
    test("accepts a refusal by Access and refuses a page served with no credential", async () => {
        expect(
            await askOnce("backstage", () =>
                Promise.resolve(reply(302, "", "text/html")),
            ),
        ).toBe(true);
        expect(
            await askOnce("backstage", () =>
                Promise.resolve(
                    reply(200, "<html>Backstage</html>", "text/html"),
                ),
            ),
        ).toBe(false);
    });
});

describe("the Workers", () => {
    test("are the ones of the facts, and a name that is not one is refused with the list", () => {
        expect(parseWorker("status")).toBe("status");
        expect(() => parseWorker("nobody")).toThrow(
            /the Workers are build-cache, sites, status, backstage/,
        );
    });
});

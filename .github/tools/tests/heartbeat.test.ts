import { describe, expect, test } from "vitest";

import { addressOf, ping } from "../src/heartbeat.ts";

const URL = "https://hc-ping.com/0a1b2c3d-4e5f";
const answering = (status: number) => {
    const asked: string[] = [];
    const call = ((input: string) => {
        asked.push(input);
        return Promise.resolve(new Response("", { status }));
    }) as unknown as typeof fetch;
    return { asked, call };
};

describe("the ping of a heartbeat", () => {
    test("calls the address of the workflow and never prints it", async () => {
        const { asked, call } = answering(200);
        const told = await ping(
            JSON.stringify({ backup: URL, weekly: "x" }),
            "backup",
            call,
        );
        expect(told).toBe("told");
        expect(asked).toEqual([URL]);
    });

    test("waits, calling nothing, while the secret or the check has no address yet", async () => {
        for (const urls of [
            undefined,
            "",
            "  ",
            "{}",
            JSON.stringify({ weekly: URL }),
        ]) {
            const { asked, call } = answering(200);
            expect(await ping(urls, "backup", call), String(urls)).toBe(
                "skipped",
            );
            expect(asked).toEqual([]);
            expect(addressOf(urls, "backup")).toBeNull();
        }
    });

    test("refuses an address that is not the service's, and calls nothing (the companion)", async () => {
        for (const urls of [
            "not json",
            "[]",
            JSON.stringify({ backup: "http://hc-ping.com/0a1b" }),
            JSON.stringify({ backup: "https://hc-ping.com.evil.test/0a1b" }),
            JSON.stringify({ backup: "https://hc-ping.com/0a1b?x=1" }),
            JSON.stringify({ backup: 7 }),
        ]) {
            const { asked, call } = answering(200);
            await expect(ping(urls, "backup", call), urls).rejects.toThrow(
                /not a JSON object|not the service's/,
            );
            expect(asked).toEqual([]);
        }
    });

    test("fails, naming the status and not the address, when the service never answers well (the companion)", async () => {
        const { asked, call } = answering(500);
        const fault = await ping(
            JSON.stringify({ backup: URL }),
            "backup",
            call,
        ).catch((e: Error) => e.message);
        expect(fault).toBe(
            "the heartbeat of backup could not be told (status 500)",
        );
        expect(asked).toHaveLength(4);
    });
});

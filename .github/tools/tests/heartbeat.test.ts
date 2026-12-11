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
        await ping(
            JSON.stringify({ backup: URL, weekly: "x" }),
            "backup",
            call,
        );
        expect(asked).toEqual([URL]);
    });

    test("refuses an address that is not the service's, and calls nothing (the companion)", async () => {
        for (const urls of [
            "",
            "not json",
            "{}",
            JSON.stringify({ weekly: URL }),
            JSON.stringify({ backup: "http://hc-ping.com/0a1b" }),
            JSON.stringify({ backup: "https://hc-ping.com.evil.test/0a1b" }),
            JSON.stringify({ backup: "https://hc-ping.com/0a1b?x=1" }),
        ]) {
            const { asked, call } = answering(200);
            await expect(ping(urls, "backup", call), urls).rejects.toThrow(
                "has no address yet",
            );
            expect(asked).toEqual([]);
            expect(addressOf(urls, "backup")).toBeNull();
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

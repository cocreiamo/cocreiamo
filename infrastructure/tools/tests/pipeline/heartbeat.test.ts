// The heartbeat calls only the address of the service.
import { expect } from "vitest";

import { ADDRESS, heartbeat } from "../../src/pipeline/heartbeat.ts";
import { fake, variant } from "./support.ts";

async function beat(url: string | null) {
    const f = fake({
        respond: (call) =>
            call.program === "terragrunt"
                ? url === null
                    ? { status: 1 }
                    : { stdout: url }
                : undefined,
        answer: () => ({ body: {} }),
    });
    f.write("monitoring/terragrunt.hcl");
    const code = await heartbeat(f.context);
    return { f, code };
}

variant(
    "test_the_heartbeat_calls_only_the_address_of_the_service",
    async () => {
        const url = "https://hc-ping.com/0a1b2c3d-4e5f";
        const { f, code } = await beat(url);
        expect(code).toBe(0);
        expect(f.fetched.map((x) => x.url)).toEqual([url]);
        expect([...f.printed, ...f.errors].join("\n")).not.toContain(url);
    },
    async () => {
        const { f, code } = await beat("https://example.org/0a1b");
        expect(code).toBe(1);
        expect(f.fetched).toEqual([]);
    },
);

variant(
    "test_the_heartbeat_calls_only_the_address_of_the_service_other_address",
    async () => {
        for (const url of [
            "http://hc-ping.com/0a1b",
            "https://example.org/0a1b",
            "https://hc-ping.com/XYZ",
            "https://hc-ping.com/0a1b?x=1",
            "https://hc-ping.com.evil.test/0a1b",
            "",
            null,
        ]) {
            const { f, code } = await beat(url);
            expect(code, String(url)).toBe(1);
            expect(f.errors).toContain(
                "the heartbeat has no address yet: nothing is told",
            );
            expect(f.fetched).toEqual([]);
        }
    },
    () => {
        expect(ADDRESS.test("https://hc-ping.com/0a1b2c3d-4e5f")).toBe(true);
    },
);

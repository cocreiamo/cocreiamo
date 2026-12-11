import { describe, expect, test } from "vitest";

import { heartbeatHandover } from "../../src/pipeline/heartbeat-handover.ts";
import { fake } from "./support.ts";

const URL = "https://hc-ping.com/0a1b2c3d-4e5f";

async function hand(output: string | null) {
    const f = fake({
        respond: (call) =>
            call.program === "terragrunt"
                ? output === null
                    ? { status: 1 }
                    : { stdout: output }
                : undefined,
    });
    f.write("monitoring/terragrunt.hcl");
    return { f, code: await heartbeatHandover(f.context) };
}

describe("the handover of the heartbeats", () => {
    test("gives the addresses to the Environment updates through the input of gh, and prints none", async () => {
        const { f, code } = await hand(JSON.stringify({ backup: URL }));
        expect(code).toBe(0);
        expect(f.callsOf("gh")).toEqual([
            "gh secret set HEARTBEAT_URLS --repo cocreiamo/cocreiamo --env updates",
        ]);
        const gh = f.calls.find((c) => c.program === "gh");
        expect(gh?.options.input).toBe(JSON.stringify({ backup: URL }));
        expect(
            [...f.printed, ...f.errors, ...f.calls.map((c) => c.line)].join(
                "\n",
            ),
        ).not.toContain(URL);
    });

    test("hands over nothing when an address is not the service's or there is none (the companion)", async () => {
        for (const output of [
            null,
            "",
            "not json",
            "{}",
            JSON.stringify({ backup: "http://hc-ping.com/0a1b" }),
            JSON.stringify({ backup: URL, weekly: "https://example.org/x" }),
        ]) {
            const { f, code } = await hand(output);
            expect(code, String(output)).toBe(1);
            expect(f.callsOf("gh")).toEqual([]);
            expect(f.errors).toContain(
                "the heartbeats have no addresses yet: nothing is handed over",
            );
        }
    });
});

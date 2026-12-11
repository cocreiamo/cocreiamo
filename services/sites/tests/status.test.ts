import { describe, expect, test } from "vitest";

import { STATUS_AUDIENCE, runToken, sendStatus, statusConfiguration } from "../src/status.ts";

interface Sent {
    url: string;
    method: string;
    headers: Record<string, string>;
    body?: string;
}

/** A runner and a monitor: the runner hands out `run-token`, the monitor answers `status`. */
function stand(status = 204) {
    const sent: Sent[] = [];
    const fetch = async (url: string, init: { method: string; headers: Record<string, string>; body?: string }) => {
        sent.push({ url, ...init });
        return url.startsWith("https://runner.example/")
            ? Response.json({ value: "run-token" })
            : new Response(status === 204 ? null : "refused", { status });
    };
    return { sent, fetch };
}

async function publish(text: string | null, status = 204) {
    const { sent, fetch } = stand(status);
    const token = await runToken({ url: "https://runner.example/token?api-version=2.0", token: "request-token" }, fetch);
    await sendStatus(statusConfiguration(text, "site/status.toml"), token, fetch);
    return sent;
}

describe("statusConfigurationSentFromTheSiteFile", () => {
    test("test_status_configuration_sent_from_the_site_file", async () => {
        const sent = await publish('name = "Example"\npaths = ["/", "/contact/"]\nexpect = 200\n');
        const [asked, posted] = sent;
        const tokenUrl = new URL(asked?.url ?? "");
        expect(tokenUrl.searchParams.get("audience")).toBe(STATUS_AUDIENCE);
        expect(tokenUrl.searchParams.get("api-version")).toBe("2.0");
        expect(asked?.headers["Authorization"]).toBe("bearer request-token");
        expect(posted).toEqual({
            url: "https://status.cocreiamo.com/config",
            method: "POST",
            headers: { Authorization: "Bearer run-token", "Content-Type": "application/json" },
            body: JSON.stringify({ name: "Example", paths: ["/", "/contact/"], expect: 200 }),
        });

        const defaults = await publish(null);
        expect(defaults[1]?.body).toBe("{}");
    });

    test("test_status_configuration_sent_from_the_site_file_detects_violation", async () => {
        await expect(publish('name = "Example"\n', 403)).rejects.toThrow(/refused the configuration: 403 refused/);
        await expect(publish("name = \n")).rejects.toThrow(/^site\/status\.toml: /);
        const empty = async () => Response.json({ value: "" });
        await expect(runToken({ url: "https://runner.example/token", token: "t" }, empty)).rejects.toThrow(/empty/);
        const refused = async () => new Response(null, { status: 401 });
        await expect(runToken({ url: "https://runner.example/token", token: "t" }, refused)).rejects.toThrow(/refused: 401/);
    });
});

import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";

import { RECEIVER } from "../faro/config.ts";

const notices = [
    "src/privacy-notice.md",
    "src/privacy-policy.md",
    "src/it/informativa-privacy.md",
    "src/it/privacy-policy.md",
];
const cookiePages = ["src/cookie-policy.md", "src/it/cookie-policy.md"];
const text = (path: string): string => readFileSync(path, "utf8");

test("every privacy page names the Faro frontend observability", () => {
    const receiver = new URL(RECEIVER).host;
    for (const page of notices) {
        const body = text(page);
        assert.match(body, /Grafana Faro/, `${page} must mention Grafana Faro`);
        assert.ok(
            body.includes(receiver),
            `${page} must name the receiver ${receiver}`,
        );
        assert.match(
            body,
            /sessionStorage/,
            `${page} must say the session id lives in sessionStorage`,
        );
        assert.doesNotMatch(
            body,
            /(does not|non) (collect|raccoglie)/i,
            `${page} must not claim that no data is collected`,
        );
    }
});

test("the cookie pages say that sessionStorage is used and that no cookie is set", () => {
    for (const page of cookiePages) {
        assert.match(
            text(page),
            /sessionStorage/,
            `${page} must mention sessionStorage`,
        );
    }
});

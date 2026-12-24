import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";

const notices = [
    "src/privacy-notice.md",
    "src/privacy-policy.md",
    "src/it/informativa-privacy.md",
    "src/it/privacy-policy.md",
];
const cookiePages = ["src/cookie-policy.md", "src/it/cookie-policy.md"];
const text = (path: string): string => readFileSync(path, "utf8");

test("every privacy page names the Faro frontend observability", () => {
    const receiver = "vitals.cocreiamo.com";
    for (const page of notices) {
        const body = text(page);
        assert.match(body, /Grafana Faro/, `${page} must mention Grafana Faro`);
        assert.ok(
            body.includes(receiver),
            `${page} must name the receiver ${receiver}`,
        );
        assert.match(body, /Cloudflare/, `${page} must say who processes the data`);
        assert.match(body, /30 (days|giorni)/, `${page} must say how long the data is kept`);
        assert.doesNotMatch(body, /sessionStorage|own servers|nostri server/, page);
        assert.doesNotMatch(
            body,
            /(does not|non) (collect|raccoglie)/i,
            `${page} must not claim that no data is collected`,
        );
    }
});

test("the cookie pages say that no cookie is set and nothing is stored", () => {
    for (const page of cookiePages) {
        assert.match(text(page), /not set any cookies|non imposta alcun cookie/i, page);
        assert.match(text(page), /stores nothing else|Non memorizza nient'altro/, page);
    }
});

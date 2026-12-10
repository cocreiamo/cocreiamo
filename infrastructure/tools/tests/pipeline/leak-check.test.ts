// The daily search of the public logs lets through an identifier that grants nothing, and finds a private value.
import { expect } from "vitest";

import { findings, privateValues } from "../../src/pipeline/leak-check.ts";
import { MARKER, variant } from "./support.ts";

/** One value that is private, one identifier that grants nothing and one file only another identity may read. */
function values() {
    const clear: Record<string, unknown> = {
        "dns/inputs.enc.yaml": {
            zones: { "plain-example-0": { name: `${MARKER}.example` } },
        },
        "bootstrap/inputs.enc.yaml": {
            organization_id: "123456789012",
            contacts: ["x"],
        },
    };
    return privateValues(
        [
            "dns/inputs.enc.yaml",
            "bootstrap/inputs.enc.yaml",
            "secrets/apply/X.enc.yaml",
        ],
        (name) => {
            const content = clear[name];
            return content === undefined
                ? { ok: false, text: "" }
                : { ok: true, text: JSON.stringify(content) };
        },
    );
}

variant(
    "test_no_private_value_in_a_public_log",
    () => {
        const found = values();
        expect(found.map(([where]) => where)).toEqual([
            "dns/inputs.enc.yaml: zones.plain-example-0.name",
        ]);
        expect(
            findings("nothing here\nrole 123456789012 assumed\n", found),
        ).toEqual([]);
    },
    () => {
        // It finds a private value, and says where the value is kept, never the value.
        const log = `step one\nrole 123456789012 assumed\nresolving ${MARKER}.example\n`;
        const found = findings(log, values());
        expect(found).toEqual([
            "dns/inputs.enc.yaml: zones.plain-example-0.name",
        ]);
        expect(found.join()).not.toContain(MARKER);
    },
);

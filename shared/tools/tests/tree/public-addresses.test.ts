import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import {
    addressFaults,
    DOMAIN,
    EXCLUDED,
    ownerFaults,
} from "../../src/lib/public-addresses.ts";
import { trackedText, type TextFile } from "../../src/lib/tracked-text.ts";
import { MONOREPO } from "../helpers/tree-roots.ts";

interface Tree {
    readonly files: readonly TextFile[];
    readonly codeowners: string;
}

const check = (tree: Tree): string[] => [
    ...tree.files.flatMap(addressFaults),
    ...ownerFaults(tree.codeowners),
];

// Written in pieces so that this file holds no address of its own.
const at = "@";
const person = `first.last${at}${DOMAIN}`;

const faults = (text: string): string[] =>
    addressFaults({ name: "a.md", text });

describe("addresses", () => {
    test("each kind of address and owner", () => {
        expect(faults(`Contact: mailto:${person}`)).toHaveLength(1);
        expect(faults(`write to someone${at}gmail.com`)).toHaveLength(1);
        expect(faults(`info${at}${DOMAIN}`)).toEqual([]);
        expect(faults(`user${at}example.org, t${at}e.test`)).toEqual([]);
        expect(
            ownerFaults(`* ${at}cocreiamo/founder\n/www/ ${at}a-person\n`),
        ).toHaveLength(1);
        expect(ownerFaults(`* ${at}cocreiamo/founder\n`)).toEqual([]);
    });
});

fitness("everyAddressInTheTextIsARoleOrAnExample", {
    check,
    conforming: {
        files: trackedText(MONOREPO, [".", ...EXCLUDED]),
        codeowners: readFileSync(join(MONOREPO, "CODEOWNERS"), "utf8"),
    },
    violating: {
        input: {
            files: [{ name: "a.md", text: `Contact: mailto:${person}` }],
            codeowners: `* ${at}cocreiamo/founder\n/www/ ${at}a-person\n`,
        },
        violations: [
            `a.md: an address that is no declared role or example, at ${DOMAIN}`,
            "CODEOWNERS: @a-person is not a team",
        ],
    },
});

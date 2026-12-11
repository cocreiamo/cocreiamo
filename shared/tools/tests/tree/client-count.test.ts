import { describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import { countFaults, EXCLUDED } from "../../src/lib/client-count.ts";
import { trackedText } from "../../src/lib/tracked-text.ts";
import { MONOREPO } from "../helpers/tree-roots.ts";

// Written in pieces so that this file holds no count of its own.
const say = (...words: string[]): string => words.join(" ");

const faults = (text: string): string[] =>
    countFaults({ name: "a.md", text });

describe("client count", () => {
    test("a number next to a client noun is a fault; one and slugs are not", () => {
        expect(faults(say("the", "two", "client", "sites"))).toHaveLength(1);
        expect(faults(say("2", "clienti"))).toHaveLength(1);
        expect(faults(say("sites of", "three", "tenants"))).toHaveLength(1);
        expect(faults(say("both", "customers"))).toHaveLength(1);
        expect(faults(say("one", "tenant"))).toEqual([]);
        expect(faults("2026-12-04-client-tenants")).toEqual([]);
        expect(faults(say("two", "repositories the", "client"))).toEqual([]);
    });
});

fitness("theTextNeverCountsTheClients", {
    check: (files: readonly { name: string; text: string }[]) =>
        files.flatMap(countFaults),
    conforming: trackedText(MONOREPO, [".", ...EXCLUDED]),
    violating: {
        input: [{ name: "a.md", text: say("the", "two", "client", "sites") }],
        violations: [`a.md:1: a count of clients: "two client"`],
    },
});

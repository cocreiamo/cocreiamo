import { expect, test } from "vitest";

import { architectureOf, mapFaults } from "../src/models/architecture.ts";
import { dueBy, handEntries, handReport } from "../src/models/by-hand.ts";
import {
    cellFaults,
    isEncrypted,
    tenantsFaults,
} from "../src/models/cell-inputs.ts";

const ENC = "ENC[AES256_GCM,data:x,iv:y,tag:z,type:str]";

test("a cell with encrypted values has no fault", () => {
    expect(
        cellFaults({
            zones: { "a-b-0": { id: ENC, name: ENC, dnssec: ENC } },
            project: { project_id: ENC, labels: {} },
            catch_all: { "a-b-0": { enabled: ENC, forward_to: [ENC] } },
            sops: { version: "3" },
        }),
    ).toEqual([]);
});

test("a value in clear, a field and a section that are not known are named without their value", () => {
    const faults = cellFaults({
        zones: { "a-b-0": { id: "secret-value", colour: ENC } },
        other: {},
    });
    expect(faults).toEqual([
        "zones.a-b-0.id: is not encrypted",
        "zones.a-b-0.colour: is not a field of zones",
        "other: is not a section of a cell",
    ]);
    expect(faults.join()).not.toContain("secret-value");
});

test("tenants have a codename, a name and domains, encrypted", () => {
    expect(tenantsFaults({ "a-b": { name: ENC, domains: [ENC] } })).toEqual([]);
    expect(tenantsFaults({ nope: { name: "clear" } })).toEqual([
        "nope: is not a codename",
        "nope.domains: is missing",
        "nope.name: is not encrypted",
    ]);
    expect(isEncrypted([])).toBe(true);
});

const map = (nodes: Record<string, string>, edges: object[]) =>
    architectureOf("architecture.toml", {
        groups: { unit: "Units" },
        nodes,
        edges,
    });

test("a map whose nodes and edges agree has no fault", () => {
    expect(
        mapFaults(
            map({ "unit:a": "a", "unit:b": "b" }, [
                { from: "unit:a", to: "unit:b", what: "gives" },
            ]),
        ),
    ).toEqual([]);
});

test("a node of a kind with no group and an edge to nowhere are found", () => {
    expect(
        mapFaults(
            map({ "host:a": "a" }, [
                { from: "host:a", to: "unit:z", what: "x" },
            ]),
        ),
    ).toEqual([
        "host:a has a kind with no group",
        "an edge names unit:z, which is no node",
    ]);
});

test("hand entries and deadlines are answered by their accessors", () => {
    expect(handEntries({ edge: [{ what: "w", why: "y" }] })).toEqual([
        { platform: "edge", what: "w", why: "y" },
    ]);
    const deadlines = [
        { what: "b", expires: "2027-02-01", renew: "r" },
        { what: "a", expires: "2027-01-01", renew: "r" },
    ];
    expect(dueBy(deadlines, "2027-01-15").map((d) => d.what)).toEqual(["a"]);
});

test("the entries are listed by how they leave, and the section of what was left out is no entry", () => {
    const entry = {
        what: "w",
        why: "y",
        provider: "p",
        where_set: "console" as const,
        owner_role: "founder" as const,
        api: "none" as const,
        status: "current" as const,
        next_check: "2027-03-09",
    };
    const report = handReport({
        edge: [
            { ...entry, exit: "none: stays" },
            { ...entry, what: "v", exit: "work: work/a.md" },
        ],
        not_adopted: [{ what: "n", why: "m" }],
    }).join("\n");
    expect(report).toContain("none: 1 of 2");
    expect(report).toContain("when: 0 of 2");
    expect(report).toContain("work: 1 of 2");
    expect(report).toContain(
        "- [current] p, console, founder: v (work: work/a.md)",
    );
    expect(report).not.toContain(": n ");
});

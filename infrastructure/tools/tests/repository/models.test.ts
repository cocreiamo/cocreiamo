import { readdirSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import { loadArchitecture, mapFaults } from "../../src/models/architecture.ts";
import {
    dueBy,
    handEntries,
    loadConfiguredByHand,
    loadDeadlines,
} from "../../src/models/by-hand.ts";
import {
    cellFaults,
    loadEncrypted,
    tenantsFaults,
} from "../../src/models/cell-inputs.ts";

const infrastructure = resolve(import.meta.dirname, "../../..");

test("architecture.toml has the typed shape and no fault in itself", () => {
    const map = loadArchitecture(join(infrastructure, "architecture.toml"));
    expect(Object.keys(map.nodes).length).toBeGreaterThan(0);
    expect(mapFaults(map)).toEqual([]);
});

test("configured-by-hand.yaml and deadlines.yaml load against their schemas", () => {
    expect(
        handEntries(
            loadConfiguredByHand(
                join(infrastructure, "configured-by-hand.yaml"),
            ),
        ).length,
    ).toBeGreaterThan(0);
    expect(
        Array.isArray(
            dueBy(
                loadDeadlines(join(infrastructure, "deadlines.yaml")),
                "2999-01-01",
            ),
        ),
    ).toBe(true);
});

function cellFiles(): string[] {
    const found: string[] = [];
    for (const entry of readdirSync(join(infrastructure, "cells"), {
        withFileTypes: true,
    })) {
        if (!entry.isDirectory()) continue;
        if (entry.name === "clients")
            for (const client of readdirSync(
                join(infrastructure, "cells/clients"),
            ))
                found.push(
                    join(
                        infrastructure,
                        "cells/clients",
                        client,
                        "inputs.enc.yaml",
                    ),
                );
        else
            found.push(
                join(infrastructure, "cells", entry.name, "inputs.enc.yaml"),
            );
    }
    return found;
}

test("the inputs of every cell have the typed structure and every value is encrypted", () => {
    const files = cellFiles();
    expect(files.length).toBeGreaterThan(0);
    for (const file of files) {
        expect(cellFaults(loadEncrypted(file)), file).toEqual([]);
    }
});

test("tenants.enc.yaml has the typed structure and every value is encrypted", () => {
    expect(
        tenantsFaults(loadEncrypted(join(infrastructure, "tenants.enc.yaml"))),
    ).toEqual([]);
});

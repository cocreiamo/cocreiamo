// The committed compliance model against its contract and the tree it describes.
import { existsSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect } from "vitest";

import {
    faults,
    type Model,
    observe,
    type Readings,
    readModel,
    shapeFaults,
} from "../../src/lib/compliance.ts";
import { assessTree } from "../../src/lib/compliance-run.ts";
import { pair } from "../helpers/pair.ts";

const MONOREPO = resolve(import.meta.dirname, "../../../..");

pair(
    "test_committed_compliance_model_holds_its_contract",
    async () => {
        const done = await assessTree(MONOREPO, "2026-12-10", null);
        expect(shapeFaults(done.model)).toEqual([]);
        expect(
            faults(
                done.model,
                done.observed,
                done.readings,
                (path) => existsSync(join(MONOREPO, path)),
                (path) => readFileSync(join(MONOREPO, path), "utf8"),
            ),
        ).toEqual([]);
        expect(done.assessed.length).toBeGreaterThanOrEqual(1168);
    },
    () => {
        const real = readModel(MONOREPO);
        const [framework, catalog] = Object.entries(real.catalogs)[0] ?? [];
        const [id, item] = Object.entries(catalog?.items ?? {})[0] ?? [];
        if (
            framework === undefined ||
            catalog === undefined ||
            id === undefined ||
            item === undefined
        )
            throw new Error("the committed model has no item");
        const mutated: Model = {
            ...real,
            catalogs: {
                ...real.catalogs,
                [framework]: {
                    ...catalog,
                    items: {
                        ...catalog.items,
                        [id]: { ...item, status: "met" } as never,
                    },
                },
            },
        };
        expect(shapeFaults(mutated)).toEqual([
            `${framework} ${id}: status is written by hand`,
        ]);
    },
);

// The answer to runs-wordpress cannot turn to no while a WordPress theme is in this tree; the client
// sites of the private monorepo are out of its reach (decision 2026-12-10-the-ten-facts-of-the-organization-are-answered).
function wordpressFaults(value: boolean): string[] {
    const real = readModel(MONOREPO);
    const fact = real.facts["runs-wordpress"];
    if (fact === undefined || fact.state !== "answered")
        throw new Error("the committed model does not answer runs-wordpress");
    const m: Model = {
        ...real,
        facts: { ...real.facts, "runs-wordpress": { ...fact, value } },
    };
    const tree = {
        files: ["clients/site/wp-content/themes/a-theme/style.css"],
        read: () => "",
    };
    const facts = {
        repositories: {},
        sites: {},
        clients: {},
        environments: {},
        inHouse: {},
    };
    const readings: Readings = {
        today: "2026-12-10",
        titles: new Set(),
        requirements: new Set(),
        verifications: {},
        byHand: new Set(),
        runs: null,
        certificates: null,
        scorecard: null,
    };
    return faults(
        m,
        observe(m, facts, tree),
        readings,
        () => true,
        () => "",
    ).filter((f) => f.startsWith("fact runs-wordpress"));
}

pair(
    "test_runs_wordpress_cannot_be_denied_beside_a_theme",
    () => {
        expect(wordpressFaults(true)).toEqual([]);
    },
    () => {
        expect(wordpressFaults(false)).toEqual([
            "fact runs-wordpress is declared false, but wordpress-theme finds clients/site/wp-content/themes/a-theme/style.css",
        ]);
    },
);

// The committed compliance model against its contract and the tree it describes.
import { existsSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect } from "vitest";

import {
    faults,
    type Model,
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

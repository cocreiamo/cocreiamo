// The catalog written from what is declared (src/lib/catalog.ts): the check runs on the monorepo itself,
// and each companion builds a small tree with one deliberate fault.
import { resolve } from "node:path";

import { expect } from "vitest";

import { facts } from "../../../core/src/facts.ts";
import { verifies } from "../../../core/src/testing.ts";
import {
    faultsOf,
    generatedFiles,
    resourceBlocks,
    write,
    type CatalogFacts,
    type Declared,
} from "../../src/lib/catalog.ts";
import { scratch, write as put } from "../helpers/scratch-repo.ts";

const MONOREPO = resolve(import.meta.dirname, "../../../..");

const CATALOG: CatalogFacts = {
    owner: "team",
    domains: { platform: { description: "The platform." } },
    systems: { base: { description: "The base.", domain: "platform" } },
    resourceTypes: {
        cloudflare_r2_bucket: {
            type: "object-storage-bucket",
            system: "base",
            description: "A bucket",
        },
    },
    notCatalogued: { github_team: "a team is a group" },
};
const DECLARED: Declared = {
    catalog: CATALOG,
    repositories: ["one"],
    hostnames: ["a.example.test"],
};
const BUCKET = `resource "cloudflare_r2_bucket" "cache" {\n  name = "the-cache"\n}\n`;
const TEAM = `resource "github_team" "team" {\n  name = "team"\n}\n`;
const DESCRIPTOR = `apiVersion: backstage.io/v1alpha1\nkind: Component\nmetadata:\n  name: thing\nspec:\n  owner: team\n  system: base\n`;

/** A tree whose infrastructure declares `tf`, written once by the generator. */
function tree(tf = BUCKET + TEAM, descriptor = DESCRIPTOR): string {
    const root = scratch();
    put(root, "mise.toml", '[monorepo]\nconfig_roots = ["thing"]\n');
    put(root, "infrastructure/unit/unit.tf", tf);
    put(root, "thing/catalog-info.yaml", descriptor);
    write(root, DECLARED);
    return root;
}

verifies(
    "everyDeclaredThingHasAnEntryInTheCatalog",
    () => {
        const declared: Declared = {
            catalog: facts.catalog,
            repositories: Object.keys(facts.repositories),
            hostnames: [],
        };
        const faults = faultsOf(MONOREPO, declared).filter(
            (fault) => !fault.includes("differs from what the generator"),
        );
        expect(faults).toEqual([]);
        expect(resourceBlocks(MONOREPO).length).toBeGreaterThan(50);
    },
    () => {
        expect(faultsOf(tree(), DECLARED)).toEqual([]);
        const bucket = generatedFiles(DECLARED, resourceBlocks(tree()));
        expect(bucket["catalog/infrastructure-resources.yaml"]).toContain(
            "cocreiamo.com/opentofu: infrastructure/unit.cloudflare_r2_bucket.cache",
        );
        const wrong: Record<string, string> = {
            "a resource type nobody classified": tree(
                BUCKET + TEAM + `resource "cloudflare_queue" "q" {\n}\n`,
            ),
            "a descriptor with an unknown system": tree(
                BUCKET + TEAM,
                DESCRIPTOR.replace("system: base", "system: ghost"),
            ),
            "a descriptor with an owner that is no team": tree(
                BUCKET + TEAM,
                DESCRIPTOR.replace("owner: team", "owner: nobody"),
            ),
        };
        for (const [label, root] of Object.entries(wrong))
            expect(faultsOf(root, DECLARED), label).not.toEqual([]);
        const stale = tree();
        put(
            stale,
            "infrastructure/unit/more.tf",
            `resource "cloudflare_r2_bucket" "more" {\n}\n`,
        );
        expect(faultsOf(stale, DECLARED).join("\n")).toContain(
            "differs from what the generator writes",
        );
    },
);

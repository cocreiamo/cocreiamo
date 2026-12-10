// The schemas of the configuration files that are not code (src/lib/schemas-check.ts).
import { resolve } from "node:path";

import { expect } from "vitest";

import { loadSchemaMap } from "../../../core/src/map.ts";
import { verifies } from "../../../core/src/testing.ts";
import { vetData } from "../../../core/src/vet.ts";
import { faultsOf, MAP } from "../../src/lib/schemas-check.ts";
import { repositoryFiles } from "../../src/lib/tree-files.ts";
import { scratch, write } from "../helpers/scratch-repo.ts";

const MONOREPO = resolve(import.meta.dirname, "../../../..");
const ENTRIES = loadSchemaMap(resolve(MONOREPO, MAP)).schema;

verifies(
    "everyConfigurationFileThatIsNotCodeMatchesItsSchema",
    () => {
        const files = repositoryFiles(MONOREPO);
        expect(files).toContain("services/status/wrangler.jsonc");
        expect(faultsOf(files, ENTRIES)).toEqual([]);
        expect(vetData(MONOREPO)).toEqual([]);
    },
    () => {
        const entries = [
            { schema: "a.json", files: ["services/*/wrangler.jsonc"] },
        ];
        expect(faultsOf(["services/x/wrangler.jsonc"], entries)).toEqual([]);
        expect(
            faultsOf(
                ["services/y/wrangler.jsonc", "services/z/wrangler.jsonc"],
                [],
            ),
        ).not.toEqual([]);
        expect(faultsOf(["infrastructure/new.yaml"], entries)).not.toEqual([]);
        const both = [
            ...entries,
            { schema: "a.json", files: ["infrastructure/ok.yaml"] },
        ];
        expect(
            faultsOf(
                [
                    "services/x/wrangler.jsonc",
                    "infrastructure/ok.yaml",
                    "infrastructure/s.enc.yaml",
                ],
                both,
            ),
        ).toEqual([]);
        expect(
            faultsOf([], entries),
            "a pattern that matches nothing is a fault",
        ).not.toEqual([]);
        const root = scratch();
        write(
            root,
            "shared/schemas/map.toml",
            '[[schema]]\nschema = "a.json"\nfiles = ["services/*/wrangler.jsonc"]\n',
        );
        write(
            root,
            "shared/schemas/a.json",
            '{"type": "object", "required": ["name"]}',
        );
        write(root, "services/x/wrangler.jsonc", "{ // no name\n}");
        expect(vetData(root)).not.toEqual([]);
    },
);

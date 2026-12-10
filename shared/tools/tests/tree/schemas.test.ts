// The schemas of the configuration files that are not code (src/lib/schemas-check.ts).
import { resolve } from "node:path";

import { expect } from "vitest";

import { loadSchemaMap } from "../../../core/src/map.ts";
import { verifies } from "../../../core/src/testing.ts";
import {
    faultsOf,
    governedBy,
    MAP,
    parseConfiguration,
    validate,
} from "../../src/lib/schemas-check.ts";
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
        expect(validate(MONOREPO, governedBy(files, ENTRIES).mapping)).toEqual(
            [],
        );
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
        expect(
            parseConfiguration(
                "w.jsonc",
                '{"a": "x//y", /* c */ "b": [1,], // d\n}',
            ),
        ).toEqual({ a: "x//y", b: [1] });
        const root = scratch();
        write(
            root,
            "shared/schemas/a.json",
            '{"type": "object", "required": ["name"]}',
        );
        write(root, "services/x/wrangler.jsonc", "{ // no name\n}");
        write(root, "infrastructure/ok.yaml", "name: x\n");
        write(root, "infrastructure/bad.json", "{");
        expect(
            validate(root, new Map([["services/x/wrangler.jsonc", "a.json"]])),
        ).not.toEqual([]);
        expect(
            validate(root, new Map([["infrastructure/ok.yaml", "a.json"]])),
        ).toEqual([]);
        expect(
            validate(root, new Map([["infrastructure/bad.json", "a.json"]])),
            "a file that is not well formed is a fault",
        ).not.toEqual([]);
    },
);

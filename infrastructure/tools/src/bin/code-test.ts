// `mise run code:test`
import { mkdirSync } from "node:fs";
import { join } from "node:path";

import { realTofu, testUnits, unitsWithTests } from "../code-test.ts";
import { rootOf } from "../pipeline/context.ts";

const root = rootOf();
mkdirSync(join(root, ".cache", "plugins"), { recursive: true });
process.exitCode = await testUnits(
    unitsWithTests(root),
    realTofu(root),
    (text) => {
        process.stdout.write(text);
    },
);

// `mise run code:test`
import { realTofu, testUnits, unitsWithTests } from "../code-test.ts";
import { rootOf } from "../pipeline/context.ts";

const root = rootOf();
process.exitCode = await testUnits(
    unitsWithTests(root),
    realTofu(root),
    (text) => {
        process.stdout.write(text);
    },
);

// `mise run secrets:set -- <NAME> [--apply]`
import { parseArgs } from "node:util";

import { realContext, rootOf } from "../pipeline/context.ts";
import { secretsSet, terminalSource } from "../secrets-set.ts";

const { values, positionals } = parseArgs({
    allowPositionals: true,
    options: { apply: { type: "boolean", default: false } },
});
const name = positionals[0];
if (name === undefined) {
    console.error("usage: secrets:set -- <NAME> [--apply]");
    process.exitCode = 2;
} else {
    process.exitCode = await secretsSet(
        realContext(rootOf()),
        name,
        values.apply ?? false,
        terminalSource,
    );
}

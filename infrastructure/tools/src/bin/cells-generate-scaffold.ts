// `mise run cells:generate-scaffold -- <codename> [--client]`
import { parseArgs } from "node:util";

import { generateScaffold } from "../cells/scaffold.ts";
import { realContext, rootOf } from "../pipeline/context.ts";

const { values, positionals } = parseArgs({
    allowPositionals: true,
    options: { client: { type: "boolean", default: false } },
});
const codename = positionals[0];
if (codename === undefined) {
    console.error("usage: cells:generate-scaffold -- <codename> [--client]");
    process.exitCode = 2;
} else {
    process.exitCode = await generateScaffold(
        realContext(rootOf()),
        codename,
        values.client ?? false,
    );
}

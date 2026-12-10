// `mise run cells:generate-inputs -- [--ref <commit>]`
import { parseArgs } from "node:util";
import { dirname } from "node:path";

import { generateInputs } from "../cells/inputs.ts";
import { realContext, rootOf } from "../pipeline/context.ts";

const { values } = parseArgs({
    options: { ref: { type: "string", default: "origin/main" } },
});
const root = rootOf();
process.exitCode = await generateInputs(
    realContext(root),
    values.ref ?? "origin/main",
    dirname(root),
);

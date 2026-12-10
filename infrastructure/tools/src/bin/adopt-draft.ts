// `mise run adopt:draft -- <kind> [--zone <zone>] [--account]`
import { parseArgs } from "node:util";

import { adoptDraft } from "../adopt.ts";
import { realContext, rootOf } from "../pipeline/context.ts";

const { values, positionals } = parseArgs({
    allowPositionals: true,
    options: {
        zone: { type: "string" },
        account: { type: "boolean", default: false },
    },
});
const kind = positionals[0];
if (kind === undefined) {
    console.error("usage: adopt:draft -- <kind> [--zone <zone>] [--account]");
    process.exitCode = 2;
} else {
    process.exitCode = await adoptDraft(realContext(rootOf()), {
        kind,
        account: values.account ?? false,
        ...(values.zone === undefined ? {} : { zone: values.zone }),
    });
}

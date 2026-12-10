// `mise run plan:show -- <run id>`
import { realContext, rootOf } from "../pipeline/context.ts";
import { planShow } from "../plan-show.ts";

const run = process.argv[2];
if (run === undefined) {
    console.error("usage: plan:show -- <run id>");
    process.exitCode = 2;
} else {
    process.exitCode = await planShow(realContext(rootOf()), run);
}

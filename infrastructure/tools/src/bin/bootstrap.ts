// `mise run bootstrap -- plan | apply | <opentofu arguments>`
import { bootstrap } from "../bootstrap.ts";
import { realContext, rootOf } from "../pipeline/context.ts";

process.exitCode = await bootstrap(
    realContext(rootOf()),
    process.argv.slice(2),
);

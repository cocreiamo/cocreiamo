// `mise run inventory:show`: the inventory of production, printed from architecture.toml.
import { main } from "../../../../shared/core/src/index.ts";
import { inventory } from "../generate/outputs.ts";
import { INFRASTRUCTURE } from "../paths.ts";

await main(() => {
    process.stdout.write(inventory(INFRASTRUCTURE));
});

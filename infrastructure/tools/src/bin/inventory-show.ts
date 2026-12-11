// `mise run inventory:show`: the inventory of production, printed from architecture.toml, and what is
// configured by hand, by how it leaves.
import { join } from "node:path";

import { main } from "../../../../shared/core/src/index.ts";
import { inventory } from "../generate/outputs.ts";
import { handReport, loadConfiguredByHand } from "../models/by-hand.ts";
import { INFRASTRUCTURE } from "../paths.ts";

await main(() => {
    const held = loadConfiguredByHand(
        join(INFRASTRUCTURE, "configured-by-hand.yaml"),
    );
    process.stdout.write(
        [inventory(INFRASTRUCTURE), ...handReport(held)].join("\n"),
    );
});

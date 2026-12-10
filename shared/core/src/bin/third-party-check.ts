// `mise run third_party:check`
import { resolve } from "node:path";

import { checkThirdParty } from "../checks/third-party.ts";
import { main } from "../command.ts";

await main(() => {
    const violations = checkThirdParty(resolve(process.argv[2] ?? "."));
    if (violations.length > 0)
        throw new Error(
            violations.map((v) => `third_party:check: ${v.message}`).join("\n"),
        );
});

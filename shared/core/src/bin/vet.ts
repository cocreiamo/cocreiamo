// `mise run typed:vet`: CUE validates the configuration files that are not code against their schemas.
import { resolve } from "node:path";

import { main } from "../command.ts";
import { vetData } from "../vet.ts";

await main(() => {
    const faults = vetData(resolve(process.argv[2] ?? "."));
    if (faults.length > 0) throw new Error(faults.join("\n"));
});

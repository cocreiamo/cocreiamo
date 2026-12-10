// `node shared/tools/src/bin/ratchet.ts vitest|pytest REPORT CONFIG`
// A coverage measure more than a point above its floor fails until the floor is raised in the same
// change (requirement `coverageFloorsFollowTheMeasure`); see lib/ratchet.ts for the two kinds.
import { main } from "../../../core/src/index.ts";
import { isKind, ratchetFiles } from "../lib/ratchet.ts";

await main(() => {
    const [kind, report, config, ...extra] = process.argv.slice(2);
    if (
        !isKind(kind) ||
        report === undefined ||
        config === undefined ||
        extra.length > 0
    ) {
        console.error("usage: ratchet.ts vitest|pytest REPORT CONFIG");
        process.exitCode = 2;
        return;
    }
    const faults = ratchetFiles(kind, report, config);
    for (const fault of faults) console.error(`ratchet: ${fault}`);
    if (faults.length > 0) process.exitCode = 1;
});

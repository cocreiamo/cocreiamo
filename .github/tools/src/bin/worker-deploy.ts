// `mise run //:worker:deploy -- <worker>`: deploys the Worker from its folder. The build-cache Worker is also
// handed the three secrets of the storage, through a file that only this user reads, removed when the step
// ends; the status Worker's migrations are applied before the code that needs them.
import { main, stream } from "../../../../shared/core/src/index.ts";

import { platform } from "../generated/workers.ts";
import {
    parseWorker,
    removeSecretsFile,
    storageSecretValues,
    writeSecretsFile,
} from "../worker.ts";

await main(() => {
    const worker = parseWorker(process.argv[2]);
    const cwd = platform.workers[worker].folder;
    if (worker === "status")
        stream(
            "npx",
            ["wrangler", "d1", "migrations", "apply", "status", "--remote"],
            { cwd },
        );
    if (worker === "build-cache") {
        const file = writeSecretsFile(storageSecretValues(process.env));
        try {
            stream("npx", ["wrangler", "deploy", "--secrets-file", file], {
                cwd,
            });
        } finally {
            removeSecretsFile(file);
        }
    } else {
        stream("npx", ["wrangler", "deploy"], { cwd });
    }
});

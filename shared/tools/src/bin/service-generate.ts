// `node "$SHARED/tools/src/bin/service-generate.ts" [--check]`, in the folder of a service: writes its
// generated files, or with --check fails when one is out of date (see lib/service-generate.ts).
import { main } from "../../../core/src/index.ts";
import { generate } from "../lib/service-generate.ts";

await main(() => {
    process.exitCode = generate(
        process.cwd(),
        process.argv.slice(2).includes("--check"),
    );
});

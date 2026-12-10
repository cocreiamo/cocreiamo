// `mise run pipeline:show-diagnostics`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { showDiagnostics } from "../pipeline/diagnostics.ts";

await main(async () => {
    process.exitCode = await showDiagnostics(
        realContext(rootOf()),
        process.argv.slice(2),
    );
});

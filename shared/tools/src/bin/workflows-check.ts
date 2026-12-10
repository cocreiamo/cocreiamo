// workflows-check: actionlint, zizmor and the guard checks of the workflows (mise task workflows:check).
import { parseArgs } from "node:util";

import { main, stream } from "../../../core/src/index.ts";

await main(() => {
    const { values } = parseArgs({
        options: { root: { type: "string", default: "." } },
    });
    stream("actionlint", [], { cwd: values.root });
    stream("zizmor", ["--offline", ".github/workflows"], { cwd: values.root });
    stream(
        process.execPath,
        [
            new URL("./workflow-guards.ts", import.meta.url).pathname,
            "--root",
            ".",
        ],
        { cwd: values.root },
    );
});

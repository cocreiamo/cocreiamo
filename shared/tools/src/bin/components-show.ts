// `mise run components:show -- <base> [--tests]`
// Prints components=<JSON list> of the components with a Bazel target a change affects, between its
// merge base with a revision and HEAD; checks=<JSON list of {folder, task}>, the jobs that check them;
// with --tests, also tests=<the affected test targets separated by spaces>, `none` when no test is
// affected, `//...` when the change cannot be compared.
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { renderShown, showComponents } from "../lib/components.ts";

await main(() => {
    const { values, positionals } = parseArgs({
        allowPositionals: true,
        options: { tests: { type: "boolean", default: false } },
    });
    const [base, ...extra] = positionals;
    if (base === undefined || extra.length > 0)
        throw new Error("usage: components-show.ts <base> [--tests]");
    for (const line of renderShown(
        showComponents(base, { withTests: values.tests }),
    ))
        console.log(line);
});

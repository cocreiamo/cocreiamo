// readiness-report: the weekly counts that may only fall (see src/lib/readiness.ts).
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import {
    blockers,
    gather,
    readPrevious,
    renderMarkdown,
    writeAll,
} from "../lib/readiness.ts";
import { dayOf, isoDay } from "../../../core/src/work.ts";
import {
    APPLICABLE_PATH,
    assessTree,
    previousApplicable,
    weeklySection,
    writeText,
} from "../lib/compliance-run.ts";

await main(async () => {
    const { values } = parseArgs({
        options: {
            root: { type: "string", default: "." },
            write: { type: "boolean", default: false },
            offline: { type: "boolean", default: false },
            today: { type: "string" },
            "fail-on-blocker": { type: "boolean", default: false },
        },
    });
    const today = values.today ?? isoDay(new Date());
    if (dayOf(today) === null) throw new Error("--today is a date yyyy-mm-dd");
    const previous = readPrevious(values.root);
    const report = await gather(values.root, today, values.offline);
    const found = blockers(report, previous);
    const compliance = weeklySection(
        await assessTree(values.root, today, null),
        previousApplicable(values.root),
    );
    const markdown = `${renderMarkdown(report, found)}\n${compliance.markdown}`;
    process.stdout.write(markdown);
    if (values.write) {
        writeText(
            values.root,
            APPLICABLE_PATH,
            `${JSON.stringify(compliance.applicable, null, 2)}\n`,
        );
        console.error(
            `written: ${writeAll(values.root, today, report, found, markdown)}`,
        );
    }
    if (found.length > 0 && values["fail-on-blocker"]) process.exitCode = 1;
});

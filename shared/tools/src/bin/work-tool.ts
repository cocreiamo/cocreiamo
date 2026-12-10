// work-tool: the records of work/, the index, the recurrence, the claim and the trailer of authorship.
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import {
    claim,
    commitMessages,
    dayOf,
    isoDay,
    REMOTE,
    runCheck,
    runIndex,
    runNext,
    trailerFaults,
} from "../../../core/src/work.ts";

function report(faults: readonly string[]): void {
    for (const fault of faults) console.error(fault);
    if (faults.length > 0) process.exitCode = 1;
}

await main(() => {
    const [command, ...rest] = process.argv.slice(2);
    const { values, positionals } = parseArgs({
        args: rest,
        allowPositionals: true,
        options: {
            root: { type: "string", default: process.cwd() },
            today: { type: "string" },
            check: { type: "boolean", default: false },
            base: { type: "string", default: `${REMOTE}/main` },
            strict: { type: "boolean", default: false },
            as: { type: "string", default: process.env["WORK_ASSIGNEE"] ?? "" },
            worktree: { type: "string" },
        },
    });
    switch (command) {
        case "check":
            return report(runCheck(values.root));
        case "next": {
            const today =
                values.today === undefined
                    ? dayOf(isoDay(new Date()))
                    : dayOf(values.today);
            if (today === null)
                throw new Error("--today is not a date yyyy-mm-dd");
            return report(runNext(values.root, today));
        }
        case "index":
            return report(runIndex(values.root, values.check));
        case "claim": {
            const record = positionals[0];
            if (record === undefined) throw new Error("claim needs a record");
            const [status, message] = claim(
                values.root,
                record,
                values.as,
                new Date(),
                values.worktree,
            );
            (status === 0 ? console.log : console.error)(message);
            if (status !== 0) process.exitCode = status;
            return;
        }
        case "trailers": {
            const faults: string[] = [];
            for (const [commit, message] of commitMessages(
                values.root,
                values.base,
            ))
                faults.push(
                    ...trailerFaults(message).map((f) => `${commit}: ${f}`),
                );
            if (values.strict) return report(faults);
            for (const fault of faults) console.error(`warning: ${fault}`);
            return;
        }
        default:
            throw new Error(
                "usage: work-tool.ts check|index|next|claim|trailers [options]",
            );
    }
});

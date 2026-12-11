// compliance: computes every item's applicability and status from the facts (src/lib/compliance.ts).
//   check   the gate of a pull request: the contract, the committed snapshot, newly applicable items
//           and weakenings against the base
//   generate writes the snapshot and the OSCAL component definition
//   report  (weekly) writes the OSCAL assessment results and the statement of applicability
import { existsSync, readFileSync } from "node:fs";
import { isDeepStrictEqual, parseArgs } from "node:util";
import { join } from "node:path";

import { main } from "../../../core/src/index.ts";
import { dayOf, isoDay } from "../../../core/src/work.ts";
import {
    assessmentResults,
    componentDefinition,
    COMPONENTS_PAGE_PATH,
    componentsPage,
    componentsPageFaults,
    countsOf,
    faults,
    lapsing,
    type Model,
    newlyApplicable,
    OSCAL_DIR,
    questions,
    snapshot,
    SNAPSHOT_PATH,
    statementOfApplicability,
    weakenings,
} from "../lib/compliance.ts";
import {
    committedSnapshot,
    assessTree,
    snapshotAt,
    snapshotText,
    writeText,
} from "../lib/compliance-run.ts";
import { fetchScorecardChecks } from "../lib/readiness.ts";

/** The last day a catalog was read: the date of the component definition, so it changes only with the model. */
function lastRead(model: Model): string {
    return (
        Object.values(model.catalogs)
            .map((c) => c.read)
            .toSorted()
            .at(-1) ?? "1970-01-01"
    );
}

await main(async () => {
    const { values, positionals } = parseArgs({
        allowPositionals: true,
        options: {
            root: { type: "string", default: "." },
            today: { type: "string" },
            "base-ref": { type: "string", default: "origin/main" },
        },
    });
    const command = positionals[0] ?? "check";
    const root = values.root;
    const today = values.today ?? isoDay(new Date());
    if (dayOf(today) === null) throw new Error("--today is a date yyyy-mm-dd");
    const exists = (path: string): boolean => existsSync(join(root, path));
    const text = (path: string): string =>
        readFileSync(join(root, path), "utf8");

    if (command === "report") {
        const scorecard = await fetchScorecardChecks("cocreiamo/cocreiamo");
        const done = await assessTree(root, today, { scorecard });
        writeText(
            root,
            `${OSCAL_DIR}/assessment-results.json`,
            `${JSON.stringify(assessmentResults(done.assessed, today), null, 2)}\n`,
        );
        writeText(
            root,
            "shared/readiness/statement-of-applicability.md",
            statementOfApplicability(done.model, done.assessed, today),
        );
        writeText(
            root,
            "shared/readiness/client-sites/statement-of-applicability.md",
            statementOfApplicability(
                done.model,
                done.clientSites,
                today,
                "client-sites",
            ),
        );
        process.stdout.write(
            `${JSON.stringify(countsOf(done.assessed), null, 2)}\n`,
        );
        return;
    }

    const done = await assessTree(root, today, null);
    if (command === "generate") {
        writeText(root, SNAPSHOT_PATH, snapshotText(done));
        writeText(
            root,
            `${OSCAL_DIR}/component-definition.json`,
            `${JSON.stringify(componentDefinition(done.model, lastRead(done.model)), null, 2)}\n`,
        );
        writeText(root, COMPONENTS_PAGE_PATH, componentsPage(done.model));
        process.stdout.write(
            `${JSON.stringify(countsOf(done.assessed), null, 2)}\n`,
        );
        return;
    }
    if (command !== "check")
        throw new Error(
            `unknown command ${command}: check, generate or report`,
        );

    const problems: string[] = faults(
        done.model,
        done.observed,
        done.readings,
        exists,
        text,
    );
    const current = snapshot(done.model, done.assessed, done.clientSites);
    const committed = committedSnapshot(root);
    if (
        committed === null ||
        !isDeepStrictEqual(committed, JSON.parse(JSON.stringify(current)))
    )
        problems.push(
            `${SNAPSHOT_PATH} is not what the model and the facts give: an applicability, a condition or an evidence changed; run mise run compliance:generate and commit it`,
        );
    problems.push(
        ...componentsPageFaults(
            done.model,
            exists(COMPONENTS_PAGE_PATH) ? text(COMPONENTS_PAGE_PATH) : null,
        ),
    );
    const base = snapshotAt(root, values["base-ref"]);
    if (base === null)
        console.error(
            `no snapshot at ${values["base-ref"]}: newly applicable items and weakenings are not compared`,
        );
    else {
        for (const c of newlyApplicable(base, current, done.assessed))
            problems.push(`${c.framework} ${c.id}: ${c.what}`);
        for (const c of weakenings(base, current, done.model))
            problems.push(
                `${c.framework} ${c.id}: ${c.what}, which needs a weakening record that names the item and a decision of the founder`,
            );
    }
    for (const line of lapsing(done.model, today))
        console.error(`soon: ${line}`);
    console.error(
        `asked of the founder: ${String(questions(done.model).length)} facts`,
    );
    process.stdout.write(
        `${JSON.stringify(countsOf(done.assessed), null, 2)}\n`,
    );
    if (problems.length > 0) {
        for (const p of problems) console.error(p);
        process.exitCode = 1;
    }
});

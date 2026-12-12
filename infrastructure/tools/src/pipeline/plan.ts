// Plans the units, saves each plan encrypted and writes the public summary (ADR-0007, ADR-0008).
//
// Writes, under .cache/pipeline/:
//   artifact/plans/   the plan of each unit, encrypted by OpenTofu
//   artifact/units    the units whose plan is not empty, one per line
//   artifact/plan.log.enc.json   everything OpenTofu printed, encrypted
//   summary.md        addresses and actions, and what differs of the Apps: the only public output
//
// GAP-002: the official action prints what this task keeps out of the log.
//
// The bootstrap is never planned here: it excludes itself (ADR-0009).
import {
    appendFileSync,
    existsSync,
    mkdirSync,
    readFileSync,
    rmSync,
    writeFileSync,
} from "node:fs";
import { dirname, join, relative } from "node:path";

import { parseJsonText } from "../../../../shared/core/src/index.ts";
import { type AppsResult, checkApps } from "./apps.ts";
import { classifyMain } from "./classify.ts";
import { capturing, type Context, finish, writeOutput } from "./context.ts";
import { checkD1, type D1Result } from "./d1-drift.ts";
import { showDiagnostics } from "./diagnostics.ts";
import {
    credentials,
    outOf,
    reportOf,
    restBearer,
    results,
    seal,
    signIn,
    walkFiles,
} from "./lib.ts";
import { type Plan, planSummary } from "./summary.ts";

/** Text for a workflow command: no line end, no percent sign, no `::` that would start another command. */
export const plain = (text: string): string =>
    text.replaceAll(/[\r%]/g, "").replaceAll("\n", ";").replaceAll("::", ": :");

/** The line a reader of the job log sees first: an error naming the unit or the stage, never a value (ADR-0008). */
export const annotation = (title: string, message: string): string =>
    `::error title=${plain(title)}::${plain(message)}`;

export interface PlanDependencies {
    readonly apps: (context: Context) => Promise<AppsResult>;
    readonly d1: (context: Context) => Promise<D1Result>;
    readonly classify: (context: Context, argv: readonly string[]) => number;
    readonly diagnostics: (context: Context, argv: readonly string[]) => number;
}

export const planDependencies: PlanDependencies = {
    apps: checkApps,
    d1: (context) => checkD1(context),
    classify: (context, argv) => classifyMain(context, argv),
    diagnostics: (context, argv) => showDiagnostics(context, argv),
};

/** The units of a plan whose `tfplan.json` the run wrote, in the order of their paths; a plan made with --affected is under "@HEAD/". */
export function plannedUnits(json: string): { unit: string; file: string }[] {
    if (!existsSync(json)) return [];
    return [...walkFiles(json)]
        .filter((file) => file.endsWith("/tfplan.json"))
        .map((file) => {
            const unit = relative(json, dirname(file));
            return { unit: unit.replace(/^@HEAD\//, ""), file };
        });
}

export function plan(
    context: Context,
    argv: readonly string[],
    dependencies: PlanDependencies = planDependencies,
): Promise<number> {
    return finish(context, async () => {
        let stage = "start";
        try {
            return await planned(context, argv, dependencies, (name) => {
                stage = name;
            });
        } catch (error) {
            context.out(
                annotation(
                    "Plan failed",
                    `stopped at the stage: ${stage} (detail in the encrypted artifact of the run)`,
                ),
            );
            throw error;
        }
    });
}

async function planned(
    context: Context,
    argv: readonly string[],
    dependencies: PlanDependencies,
    at: (stage: string) => void,
): Promise<number> {
    {
        const affected = argv.includes("--affected");
        const out = outOf(context);
        rmSync(out, { recursive: true, force: true });
        for (const part of ["artifact/plans", "json", "log"])
            mkdirSync(join(out, part), { recursive: true });
        at("sign-in");
        signIn(context);
        at("credentials");
        credentials(context, "plan");
        await restBearer(context);
        at("planning");

        // Terragrunt keeps a copy of each unit in .cache/, and would take the copies for units.
        const filter = ["--filter", "!./.cache/**"];
        if (affected) filter.push("--filter", "[origin/main...HEAD]");

        // The identity that plans cannot write the state, so it cannot lock it.
        const ran = context.exec(
            "terragrunt",
            [
                "run",
                "--all",
                "--non-interactive",
                ...filter,
                "--provider-cache",
                "--provider-cache-dir",
                join(context.root, ".cache", "providers"),
                "--out-dir",
                join(out, "artifact", "plans"),
                "--json-out-dir",
                join(out, "json"),
                "--report-file",
                join(out, "report.json"),
                "--",
                "plan",
                "-input=false",
                "-lock=false",
            ],
            { cwd: context.root },
        );
        let status = ran.status;
        writeFileSync(join(out, "log", "plan.log"), ran.stdout + ran.stderr);
        // What failed, without the detail OpenTofu printed (ADR-0008).
        if (status !== 0)
            dependencies.diagnostics(context, [
                join(out, "log", "plan.log"),
                join(out, "report.json"),
            ]);
        at("sealing");
        seal(context, "plan");
        for (const line of results(context)) context.out(line);

        // The Apps (ADR-0018) read GitHub, not the plan.
        const apps = await dependencies.apps(context);

        at("summary");
        // The summary, unit by unit.
        const unitsFile = join(out, "artifact", "units");
        writeFileSync(unitsFile, "");
        const parts: string[] = ["### Plan\n\n"];
        const inPlan = plannedUnits(join(out, "json"));
        for (const { unit, file } of inPlan) {
            const block = planSummary(
                unit,
                parseJsonText(file, readFileSync(file, "utf8")) as Plan,
            );
            if (block !== "") {
                appendFileSync(unitsFile, `${unit}\n`);
                parts.push(`${block}\n\n`);
            } else {
                parts.push(`**${unit}**: no change\n\n`);
            }
        }
        const report = join(out, "report.json");
        const failed: string[] = [];
        if (existsSync(report) && readFileSync(report, "utf8").trim() !== "") {
            for (const entry of reportOf(report)) {
                if (entry.Result === "failed") {
                    failed.push(String(entry.Name));
                    parts.push(
                        `**${String(entry.Name)}**: the plan failed\n\n`,
                    );
                }
            }
        }
        if (inPlan.length === 0 && status === 0)
            parts.push("No unit is affected.\n\n");
        parts.push(
            "Addresses and actions only. The detail is in the encrypted artifact of the run: `mise run plan:show -- <run id>`.\n",
        );
        const summary = join(out, "summary.md");
        writeFileSync(summary, parts.join(""));
        appendFileSync(summary, `### Apps\n\n${apps.lines.join("\n")}\n`);
        if (apps.code !== 0) status = 1;

        // The schemas of the D1 databases (R-D1) read the databases, not the plan.
        const d1 = await dependencies.d1(context);
        appendFileSync(summary, `\n### D1 schemas\n\n${d1.lines.join("\n")}\n`);
        if (d1.code !== 0) status = 1;

        // Where the run is read from: one line for each unit that failed, one for the Apps, one for a
        // run that stopped before any unit ran.
        for (const name of failed)
            context.out(
                annotation(
                    `Plan of ${name}`,
                    `the plan failed for the unit ${name} (the errors are above and in the encrypted artifact)`,
                ),
            );
        if (apps.code !== 0)
            context.out(
                annotation(
                    "Apps differ from their files",
                    apps.lines.join("\n"),
                ),
            );
        if (d1.code !== 0)
            context.out(
                annotation(
                    "D1 schemas differ from their migrations",
                    d1.lines.join("\n"),
                ),
            );
        if (
            status !== 0 &&
            apps.code === 0 &&
            d1.code === 0 &&
            failed.length === 0
        )
            context.out(
                annotation(
                    "Plan failed",
                    "OpenTofu failed before any unit ran (the errors are in the encrypted artifact)",
                ),
            );

        // Whether the pipeline may approve the apply by itself (ADR-0021). Only the plan of a merge
        // to main is classified: that is the commit an apply runs from.
        if (context.env["GITHUB_EVENT_NAME"] === "push") {
            const classifyArguments = [
                "classify",
                "--json-dir",
                join(out, "json"),
                "--units",
                unitsFile,
                "--changed-from",
                "HEAD~1",
                "--summary",
                summary,
            ];
            if (apps.code !== 0) classifyArguments.push("--apps-differ");
            dependencies.classify(
                capturing(context).context,
                classifyArguments,
            );
        }
        rmSync(join(out, "json"), { recursive: true, force: true });

        const changes =
            readFileSync(unitsFile, "utf8") !== "" ||
            apps.code !== 0 ||
            d1.code !== 0;
        writeOutput(context, `changes=${changes ? "true" : "false"}`);
        return status;
    }
}

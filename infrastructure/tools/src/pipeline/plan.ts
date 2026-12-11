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
    readdirSync,
    readFileSync,
    rmSync,
    writeFileSync,
} from "node:fs";
import { basename, dirname, join, relative } from "node:path";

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

/** The units of the tree that Terragrunt runs: each folder with a `terragrunt.hcl` that does not exclude itself, outside the hidden folders and the packages. */
export function unitsOf(root: string, folder = ""): string[] {
    const found: string[] = [];
    for (const entry of readdirSync(join(root, folder), {
        withFileTypes: true,
    })) {
        if (!entry.isDirectory()) continue;
        if (entry.name.startsWith(".") || entry.name === "node_modules")
            continue;
        const unit = folder === "" ? entry.name : `${folder}/${entry.name}`;
        const file = join(root, unit, "terragrunt.hcl");
        if (
            existsSync(file) &&
            !/^exclude\s*\{/m.test(readFileSync(file, "utf8"))
        )
            found.push(unit);
        found.push(...unitsOf(root, unit));
    }
    return found.toSorted();
}

/** Where `root.hcl` keeps the states of every unit: a bucket, or another backend (a throwaway tree keeps them on disk). */
export type StateStore = { kind: "bucket"; bucket: string } | { kind: "other" };

export function stateStoreOf(root: string): StateStore {
    const match = /^\s*state_bucket\s*=\s*"([^"]+)"/m.exec(
        readFileSync(join(root, "root.hcl"), "utf8"),
    );
    return match?.[1] === undefined
        ? { kind: "other" }
        : { kind: "bucket", bucket: match[1] };
}

/** The units whose state object is not in a listing of the bucket (`gcloud storage ls`, one object a line). */
export function unitsWithoutState(
    units: readonly string[],
    listing: string,
    bucket: string,
): string[] {
    const objects = new Set(listing.split("\n").map((line) => line.trim()));
    return units.filter(
        (unit) => !objects.has(`gs://${bucket}/${unit}/default.tfstate`),
    );
}

/**
 * The units the pipeline cannot plan yet: the state of a unit that never ran is created by the first
 * command that reads it, and the identity that plans cannot write the bucket (docs/runbooks/pipeline.md,
 * "Add a unit"). Only a listing that succeeded is evidence; on the maintainer's machine nothing is
 * skipped, because that plan is the one that creates the state.
 */
function stateless(context: Context): string[] {
    if (context.env["GITHUB_ACTIONS"] !== "true") return [];
    const store = stateStoreOf(context.root);
    if (store.kind === "other") return [];
    const { bucket } = store;
    const listing = context.exec("gcloud", [
        "storage",
        "ls",
        `gs://${bucket}/**`,
    ]);
    if (listing.status !== 0) return [];
    return unitsWithoutState(unitsOf(context.root), listing.stdout, bucket);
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
        const skipped = stateless(context);

        // Terragrunt keeps a copy of each unit in .cache/, and would take the copies for units.
        const filter = ["--filter", "!./.cache/**"];
        if (affected) filter.push("--filter", "[origin/main...HEAD]");
        for (const unit of skipped) filter.push("--filter", `!./${unit}`);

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
        for (const unit of skipped) {
            parts.push(
                `**${unit}**: not planned: it has no state yet, and the identity that plans cannot create it\n\n`,
            );
            context.out(
                `::warning title=${plain(`No state for ${unit}`)}::${plain(`the unit ${unit} has no state yet and was not planned: the founder runs \`mise run pipeline:plan -- --affected\` once on this branch with their own sign-in (docs/runbooks/pipeline.md, Add a unit), then runs this check again`)}`,
            );
        }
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
        // A unit left out for want of state may still run (the negated filter does not hold against the
        // units the Git filter finds) and fail on loading it: that is not a failure of the plan.
        const isSkipped = (name: string): boolean =>
            skipped.some(
                (unit) =>
                    name === unit ||
                    name === `${basename(context.root)}/${unit}`,
            );
        let skippedFailed = false;
        if (existsSync(report) && readFileSync(report, "utf8").trim() !== "") {
            for (const entry of reportOf(report)) {
                if (entry.Result !== "failed") continue;
                if (isSkipped(String(entry.Name))) {
                    skippedFailed = true;
                    continue;
                }
                failed.push(String(entry.Name));
                parts.push(`**${String(entry.Name)}**: the plan failed\n\n`);
            }
        }
        if (status !== 0 && skippedFailed && failed.length === 0) status = 0;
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

// Applies the saved plans of a run, as they were approved; never plans again (ADR-0007).
//
// Reads .cache/pipeline/artifact/, written by pipeline:plan in the same run: the encrypted plans and
// the list of the units whose plan is not empty. OpenTofu itself refuses a plan that is no longer current.
import {
    existsSync,
    mkdirSync,
    readFileSync,
    rmSync,
    writeFileSync,
} from "node:fs";
import { join } from "node:path";

import { type Context, finish, refuse } from "./context.ts";
import { showDiagnostics } from "./diagnostics.ts";
import {
    credentials,
    outOf,
    restBearer,
    results,
    seal,
    signIn,
} from "./lib.ts";

/** A unit is a directory of this repository and nothing else. */
export const UNIT = /^[a-z0-9][a-z0-9/_-]*$/;

/** Why a line of the list of units is not one to apply; none when it is. */
export function unitFault(
    unit: string,
    has: (path: string) => boolean,
): string | null {
    if (!UNIT.test(unit) || !has(`${unit}/terragrunt.hcl`))
        return "not a unit: refused";
    if (!has(`.cache/pipeline/artifact/plans/${unit}/tfplan.tfplan`))
        return `${unit}: no saved plan`;
    return null;
}

export function apply(
    context: Context,
    diagnostics: (
        context: Context,
        argv: readonly string[],
    ) => number = showDiagnostics,
): Promise<number> {
    return finish(context, async () => {
        const out = outOf(context);
        mkdirSync(join(out, "log"), { recursive: true });
        rmSync(join(out, "report.json"), { force: true });
        signIn(context);
        credentials(context, "apply");
        await restBearer(context);

        const has = (path: string): boolean =>
            existsSync(join(context.root, path));
        const list = join(out, "artifact", "units");
        const units = (existsSync(list) ? readFileSync(list, "utf8") : "")
            .split("\n")
            .filter((unit) => unit !== "");
        const filter: string[] = [];
        for (const unit of units) {
            const fault = unitFault(unit, has);
            if (fault !== null) refuse(1, fault);
            filter.push("--filter", `./${unit}`);
        }
        if (filter.length === 0) {
            context.out("nothing to apply");
            return 0;
        }

        const ran = context.exec(
            "terragrunt",
            [
                "run",
                "--all",
                "--non-interactive",
                ...filter,
                "--out-dir",
                join(out, "artifact", "plans"),
                "--report-file",
                join(out, "report.json"),
                "--",
                "apply",
                "-input=false",
            ],
            { cwd: context.root },
        );
        writeFileSync(join(out, "log", "apply.log"), ran.stdout + ran.stderr);
        rmSync(join(out, "artifact"), { recursive: true, force: true });
        // What failed, without the detail OpenTofu printed (ADR-0008).
        if (ran.status !== 0)
            diagnostics(context, [
                join(out, "log", "apply.log"),
                join(out, "report.json"),
            ]);
        seal(context, "apply");
        for (const line of results(context)) context.out(line);
        return ran.status;
    });
}

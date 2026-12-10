// The full detail of the plans and logs of a pipeline run, with the maintainer's own sign-in (ADR-0008).
// The detail is printed on this terminal and nowhere else: it holds values of resources, so it is
// never pasted in an issue, a pull request or a commit.
import { mkdirSync, readdirSync, rmSync } from "node:fs";
import { basename, dirname, join, relative } from "node:path";

import { type Context, finish, refuse } from "./pipeline/context.ts";
import { signIn } from "./pipeline/lib.ts";
import { inherit, type Runner } from "./stream.ts";

function* walk(directory: string): Generator<string> {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        const path = join(directory, entry.name);
        if (entry.isDirectory()) yield* walk(path);
        else yield path;
    }
}

/** The unit a downloaded plan belongs to: the folder under `<artifact>/plans/`, without `@HEAD/`. */
export function unitOfPlan(shown: string, file: string): string {
    const inside = relative(shown, dirname(file)).split("/");
    const at = inside.indexOf("plans");
    const unit = (at === -1 ? inside.slice(1) : inside.slice(at + 1)).join("/");
    return unit.replace(/^@HEAD\//, "");
}

export function planShow(
    context: Context,
    run: string,
    stream: Runner = inherit,
): Promise<number> {
    return finish(context, () => {
        if (!/^[0-9]+$/.test(run)) refuse(2, "a run id is a number");
        const shown = join(context.root, ".cache", "shown", run);
        rmSync(shown, { recursive: true, force: true });
        mkdirSync(shown, { recursive: true });
        signIn(context);
        const downloaded = context.exec(
            "gh",
            ["run", "download", run, "--dir", shown],
            {
                cwd: context.root,
            },
        );
        if (downloaded.status !== 0)
            refuse(downloaded.status, downloaded.stderr.trim());
        const files = [...walk(shown)].toSorted();
        for (const file of files.filter(
            (f) => basename(f) === "tfplan.tfplan",
        )) {
            const unit = unitOfPlan(shown, file);
            context.out(`==== ${unit}`);
            stream(
                context,
                "terragrunt",
                [
                    "run",
                    "--non-interactive",
                    "--log-level",
                    "error",
                    "--",
                    "show",
                    file,
                ],
                { cwd: join(context.root, unit) },
            );
        }
        for (const file of files.filter((f) => f.endsWith(".log.enc.json"))) {
            context.out(`==== ${basename(file, ".log.enc.json")} log`);
            stream(context, "sops", [
                "decrypt",
                "--input-type",
                "json",
                "--output-type",
                "binary",
                file,
            ]);
        }
    });
}

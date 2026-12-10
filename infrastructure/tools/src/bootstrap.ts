// Plan or apply the bootstrap by hand, with the maintainer's own sign-in (docs/runbooks/bootstrap.md).
//   plan             write a plan and show it
//   apply            apply the plan just written
//   <anything else>  pass it to OpenTofu through Terragrunt
// BOOTSTRAP_LOCAL_STATE=1 keeps the state on this machine: only for the first apply, when the state
// store does not exist yet. The sign-in to Google Cloud and to GitHub is taken from gcloud and gh
// for the length of the command. No credential file is written.
import { mkdirSync } from "node:fs";
import { dirname, join } from "node:path";

import { type Context, finish, refuse } from "./pipeline/context.ts";
import { inherit, type Runner } from "./stream.ts";

/** The arguments of `terragrunt run` for what the person asked; undefined when they asked nothing. */
export function terragruntArguments(
    args: readonly string[],
    plan: string,
    localState: boolean,
): string[] | undefined {
    const feature = localState ? ["--feature", "local_state=true"] : [];
    const [first, ...rest] = args;
    if (first === undefined || first === "") return undefined;
    if (first === "plan")
        return [
            "run",
            ...feature,
            "--",
            "plan",
            "-input=false",
            `-out=${plan}`,
            ...rest,
        ];
    if (first === "apply")
        return ["run", ...feature, "--", "apply", "-input=false", plan];
    return ["run", ...feature, "--", ...args];
}

export function bootstrap(
    context: Context,
    args: readonly string[],
    run: Runner = inherit,
): Promise<number> {
    return finish(context, () => {
        const plan = join(context.root, ".cache", "plans", "bootstrap.tfplan");
        const tofuCommand = terragruntArguments(
            args,
            plan,
            context.env["BOOTSTRAP_LOCAL_STATE"] === "1",
        );
        const google = context.exec("gcloud", ["auth", "print-access-token"]);
        if (google.status !== 0)
            refuse(google.status, "gcloud could not give an access token");
        const github = context.exec("gh", ["auth", "token"]);
        if (github.status !== 0)
            refuse(github.status, "gh could not give a token");
        if (tofuCommand === undefined)
            refuse(
                2,
                "usage: mise run bootstrap -- plan | apply | <opentofu arguments>",
            );
        mkdirSync(dirname(plan), { recursive: true });
        return run(context, "terragrunt", tofuCommand, {
            cwd: join(context.root, "bootstrap"),
            env: {
                GOOGLE_OAUTH_ACCESS_TOKEN: google.stdout.trim(),
                GITHUB_TOKEN: github.stdout.trim(),
            },
        });
    });
}

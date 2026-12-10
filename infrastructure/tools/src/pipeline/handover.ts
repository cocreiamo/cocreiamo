// Hands the credentials listed in secrets/handovers to the Environments that need them; no value is
// printed or written.
//
// Run by the job that applies, the only identity that can decrypt them. A secret of an Environment
// can only be written whole, so each run writes every one again: the list is the state.
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { type Context, finish, refuse } from "./context.ts";
import { credentials, installationToken, signIn } from "./lib.ts";

export interface Handover {
    readonly name: string;
    readonly repository: string;
    readonly environment: string;
    /** The name the secret is written under; `name` when the line gives none. */
    readonly as: string;
}

const NAME = /^[A-Z][A-Z0-9_]*$/;
const REPOSITORY = /^[a-z0-9.][a-z0-9._-]*$/;
const ENVIRONMENT = /^(-|[a-z][a-z0-9-]*)$/;

const isWiring = (line: string): boolean => !/^\s*(#|$)/.test(line);

/** The handovers a list states; a line that is not one is a refusal. */
export function parseHandovers(text: string): Handover[] {
    const found: Handover[] = [];
    for (const line of text.split("\n")) {
        if (!isWiring(line)) continue;
        const [name = "", repository = "", environment = "", as = "", ...rest] =
            line.trim().split(/\s+/);
        if (
            rest.length > 0 ||
            !NAME.test(name) ||
            !NAME.test(as === "" ? name : as) ||
            !REPOSITORY.test(repository) ||
            !ENVIRONMENT.test(environment)
        )
            refuse(1, "not a handover: refused");
        found.push({
            name,
            repository,
            environment,
            as: as === "" ? name : as,
        });
    }
    return found;
}

export function handover(context: Context): Promise<number> {
    return finish(context, async () => {
        const list = join(context.root, "secrets", "handovers");
        const text = existsSync(list) ? readFileSync(list, "utf8") : "";
        if (!text.split("\n").some(isWiring)) {
            context.out("nothing to hand over");
            return 0;
        }
        signIn(context);
        credentials(context, "apply");

        // The platform's interface takes a token of the installation, which it gives for a short
        // claim signed with the App's key; the key never goes to a file.
        context.env["GH_TOKEN"] = await installationToken(context, 300);

        const owner = context.env["GITHUB_REPOSITORY_OWNER"] ?? "cocreiamo";
        // The whole list is read before anything is sent: a line that is refused sends nothing after it.
        for (const item of parseHandovers(text)) {
            const value = context.env[item.name] ?? "";
            if (
                !existsSync(
                    join(
                        context.root,
                        "secrets",
                        "apply",
                        `${item.name}.enc.yaml`,
                    ),
                ) ||
                value === ""
            )
                refuse(1, `${item.name}: not a credential of secrets/apply/`);
            // "-" is the repository itself, for workflows that cannot name an Environment because a
            // tool writes them.
            const where =
                item.environment === "-" ? [] : ["--env", item.environment];
            const to =
                item.environment === "-"
                    ? item.repository
                    : `${item.environment} of ${item.repository}`;
            const sent = context.exec(
                "gh",
                [
                    "secret",
                    "set",
                    item.as,
                    "--repo",
                    `${owner}/${item.repository}`,
                    ...where,
                ],
                { input: value },
            );
            if (sent.status !== 0)
                refuse(1, `${item.name}: could not be handed to ${to}`);
            context.out(`${item.name}: handed to ${to}`);
        }
        return 0;
    });
}

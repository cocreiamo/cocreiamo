// The directory of a new cell: the one terragrunt.hcl of the template (ADR-0022); its inputs are then written with sops.
import { copyFileSync, existsSync, mkdirSync } from "node:fs";
import { join } from "node:path";

import { type Context, finish, refuse } from "../pipeline/context.ts";

export const CODENAME = /^[a-z]+-[a-z]+$/;

/** Why a new cell is refused, or nothing. */
export function scaffoldFault(
    codename: string,
    exists: boolean,
): string | undefined {
    if (!CODENAME.test(codename))
        return "a codename is two words of lower-case letters joined by a hyphen";
    if (exists) return "the cell exists already";
    return undefined;
}

export function cellDirectory(
    root: string,
    codename: string,
    client: boolean,
): string {
    return join(root, "cells", ...(client ? ["clients"] : []), codename);
}

export function generateScaffold(
    context: Context,
    codename: string,
    client: boolean,
): Promise<number> {
    return finish(context, () => {
        const directory = cellDirectory(context.root, codename, client);
        const fault = scaffoldFault(codename, existsSync(directory));
        if (fault !== undefined) refuse(2, fault);
        mkdirSync(directory, { recursive: true });
        copyFileSync(
            join(context.root, "cells", "template.hcl"),
            join(directory, "terragrunt.hcl"),
        );
        context.out(
            `written: ${directory.slice(context.root.length + 1)}/terragrunt.hcl`,
        );
        context.out(
            "next: write its inputs.enc.yaml with 'sops edit' (the shape is the variables of modules/cell)",
        );
    });
}

import { existsSync, mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { expect, test } from "vitest";

import { generateScaffold, scaffoldFault } from "../src/cells/scaffold.ts";
import { fake } from "./pipeline/support.ts";

test("a codename is two words joined by a hyphen, and an existing cell is refused", () => {
    expect(scaffoldFault("swift-lagoon", false)).toBeUndefined();
    expect(scaffoldFault("Swift", false)).toContain("two words");
    expect(scaffoldFault("swift-lagoon", true)).toBe("the cell exists already");
});

test("a new cell is the template, and a client's cell is under cells/clients/", async () => {
    const root = mkdtempSync(join(tmpdir(), "scaffold-"));
    mkdirSync(join(root, "cells"));
    writeFileSync(join(root, "cells/template.hcl"), "the template\n");
    const run = fake({ root });
    expect(await generateScaffold(run.context, "swift-lagoon", false)).toBe(0);
    expect(existsSync(join(root, "cells/swift-lagoon/terragrunt.hcl"))).toBe(
        true,
    );
    expect(await generateScaffold(run.context, "swift-lagoon", false)).toBe(2);
    expect(run.errors).toEqual(["the cell exists already"]);
    expect(await generateScaffold(run.context, "calm-harbor", true)).toBe(0);
    expect(
        existsSync(join(root, "cells/clients/calm-harbor/terragrunt.hcl")),
    ).toBe(true);
    expect(run.printed[0]).toBe("written: cells/swift-lagoon/terragrunt.hcl");
});

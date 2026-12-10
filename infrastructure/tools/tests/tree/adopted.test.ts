import { commandRunner } from "../../../../shared/core/src/process.ts";
import { existsSync, readdirSync } from "node:fs";
import { join } from "node:path";

import { expect, test } from "vitest";

import { fitness } from "../../../../shared/core/src/testing.ts";
import { adoptedFaults } from "../../src/repository/adopted.ts";
import { MONOREPO, read } from "./support.ts";

const listing = commandRunner.run(
    "git",
    [
        "ls-files",
        "--",
        "REUSE.toml",
        "**/REUSE.toml",
        ":(exclude)third_party/**",
    ],
    { cwd: MONOREPO },
);
if (listing.status !== 0)
    throw new Error(`git ls-files failed: ${listing.stderr}`);
const names = listing.stdout.split("\n").filter(Boolean);

function licences(folder: string): Set<string> {
    const found = new Set<string>();
    for (const directory of [
        join(folder, "LICENSES"),
        join(MONOREPO, "LICENSES"),
    ])
        if (existsSync(directory))
            for (const file of readdirSync(directory))
                if (file.endsWith(".txt"))
                    found.add(file.slice(0, -".txt".length));
    return found;
}

const known = licences(MONOREPO);
const files = Object.fromEntries(
    names.map((name) => [name, read(join(MONOREPO, name))]),
);
const good =
    '# Adapted from upstream.\n[[annotations]]\npath = "a"\nprecedence = "override"\nSPDX-FileCopyrightText = ["Upstream Authors", "2026 Cocreiamo"]\nSPDX-License-Identifier = "Apache-2.0"\n';

fitness("anAdoptedTextKeepsItsAuthorsLicence", {
    check: (input: Record<string, string>) =>
        Object.entries(input).flatMap(([name, text]) =>
            adoptedFaults(name, text, licences(join(MONOREPO, name, ".."))),
        ),
    conforming: {
        ...files,
        "REUSE.toml": files["REUSE.toml"] ?? "",
        "adopted/REUSE.toml": good,
    },
    violating: {
        input: { "REUSE.toml": good.replace('"Upstream Authors", ', "") },
        violations: [
            "REUSE.toml: a overrides the licence but names no author outside the organization",
        ],
    },
});

test("an adopted text: an unknown licence is reported and an own text may name only the organization", () => {
    expect(
        adoptedFaults(
            "REUSE.toml",
            good.replace("Apache-2.0", "EUPL-1.2"),
            known,
        ),
    ).toEqual(["REUSE.toml: a: no LICENSES/EUPL-1.2.txt"]);
    const own = good
        .replace("# Adapted from upstream.", "# Our pages.")
        .replace('"Upstream Authors", ', "");
    expect(adoptedFaults("REUSE.toml", own, known)).toEqual([]);
});

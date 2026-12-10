import { join } from "node:path";

import { expect, test } from "vitest";

import { bypassFaults, drillFaults } from "../../src/repository/break-glass.ts";
import {
    yamlOf,
    filesUnder,
    INFRASTRUCTURE,
    MONOREPO,
    read,
} from "./support.ts";
import { existsSync } from "node:fs";

const code = (): Record<string, string> =>
    Object.fromEntries(
        filesUnder(INFRASTRUCTURE)
            .filter((f) => f.endsWith(".tf"))
            .map((f) => [f.slice(INFRASTRUCTURE.length + 1), read(f)]),
    );

test("test_no_ruleset_of_the_code_bypasses_outside_the_one_declared_way", () => {
    const files = code();
    expect(Object.values(files).some((t) => t.includes("bypass_actors"))).toBe(
        true,
    );
    expect(bypassFaults(files)).toEqual([]);
});

test("test_no_ruleset_of_the_code_bypasses_outside_the_one_declared_way_detects_violation", () => {
    const good = read(join(INFRASTRUCTURE, "source-control", "rules.tf"));
    const variable = read(
        join(INFRASTRUCTURE, "source-control", "variables.tf"),
    );
    expect(bypassFaults({ "a.tf": good, "v.tf": variable })).toEqual([]);
    const always =
        'bypass_actors {\n  actor_type = "OrganizationAdmin"\n  bypass_mode = "always"\n}\n';
    expect(bypassFaults({ "a.tf": always })).not.toEqual([]);
    expect(
        bypassFaults({ "a.tf": always.replace("always", "exempt") }),
    ).not.toEqual([]);
    expect(
        bypassFaults({
            "a.tf": 'bypass_actors {\n  actor_type = "Team"\n  bypass_mode = "pull_request"\n}\n',
        }),
    ).not.toEqual([]);
    expect(
        bypassFaults({
            "a.tf": 'bypass_actors {\n  bypass_mode = "pull_request"\n}\n',
        }),
    ).not.toEqual([]);
    expect(
        bypassFaults({
            "a.tf": good,
            "v.tf": variable.replace(
                'var.break_glass_bypass_mode == "pull_request"',
                "true",
            ),
        }),
    ).not.toEqual([]);
});

const entry = {
    what: "drill of the break-glass of the owners",
    renew: "run it again every three months, runbook break-glass.md",
};
const book = "## Drill\n## GitHub\n## Google Cloud\n## After\n";

test("test_the_break_glass_is_drilled_every_quarter", () => {
    const path = join(MONOREPO, "architecture", "runbooks", "break-glass.md");
    const deadlines = yamlOf(
        join(INFRASTRUCTURE, "deadlines.yaml"),
    ) as (typeof entry)[];
    expect(
        drillFaults(deadlines, existsSync(path) ? read(path) : null),
    ).toEqual([]);
});

test("test_the_break_glass_is_drilled_every_quarter_detects_violation", () => {
    expect(drillFaults([entry], book)).toEqual([]);
    expect(drillFaults([], book)).not.toEqual([]);
    expect(drillFaults([entry, entry], book)).not.toEqual([]);
    expect(drillFaults([{ ...entry, renew: "sometimes" }], book)).not.toEqual(
        [],
    );
    expect(drillFaults([entry], null)).not.toEqual([]);
    expect(drillFaults([entry], book.replace("## GitHub\n", ""))).not.toEqual(
        [],
    );
});

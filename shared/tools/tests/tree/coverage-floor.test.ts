// The floors of statement coverage (requirements `statementCoverageHasAFloor` and
// `coverageFloorsFollowTheMeasure`).
//
// Each floor is a threshold of the model; the tool that fails below it (vitest of a Worker, coverage.py
// of a folder's tools) holds the same number in its own configuration, and this check compares the two
// for every component. It does not run a measurement: the coverage tasks do, and the ratchet reads
// their report.
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { expect, test } from "vitest";

import { miseTasks, parseTomlText } from "../../../core/src/index.ts";
import { floorOf, ratchetFaults, SLACK } from "../../src/lib/ratchet.ts";
import type { Kind } from "../../src/lib/ratchet.ts";
import { attributeOf } from "../helpers/sysml-attributes.ts";

const SHARED = resolve(import.meta.dirname, "..", "..", "..");
const MONOREPO = resolve(SHARED, "..");
const RATCHET = "ratchet.ts";

interface Component {
    /** The attribute of the model that holds the floor. */
    readonly attribute: string;
    readonly kind: Kind;
    readonly folder: string;
    /** The file that holds the floor of the tool: `vitest.config.js` of a Worker, the TOML of coverage.py of a folder's tools. */
    readonly config: string;
    /** Whether the check task of the folder runs the coverage (the Workers do; the slow coverage of the tools is the scheduled coverage workflow's). */
    readonly inCheck?: boolean;
    /** Whether Vitest raises the floor itself (`thresholds.autoUpdate`): the model then holds the lowest floor and no ratchet task runs. */
    readonly autoUpdate?: boolean;
}

const COMPONENTS: readonly Component[] = [
    {
        attribute: "sitesWorkerStatementCoveragePercent",
        kind: "vitest",
        folder: "services/sites",
        config: "vitest.config.ts",
    },
    {
        attribute: "statusWorkerStatementCoveragePercent",
        kind: "vitest",
        folder: "services/status",
        config: "vitest.config.ts",
    },
    {
        attribute: "buildCacheWorkerStatementCoveragePercent",
        kind: "vitest",
        folder: "services/build-cache",
        config: "vitest.config.ts",
    },
    {
        attribute: "sharedToolsStatementCoveragePercent",
        kind: "vitest",
        folder: "shared/tools",
        config: "vitest.config.ts",
        inCheck: false,
        autoUpdate: true,
    },
    {
        attribute: "infrastructureToolsStatementCoveragePercent",
        kind: "vitest",
        folder: "infrastructure/tools",
        config: "vitest.config.ts",
        inCheck: false,
    },
    {
        attribute: "architectureToolsStatementCoveragePercent",
        kind: "vitest",
        folder: "architecture/tools",
        config: "vitest.config.ts",
        inCheck: false,
        autoUpdate: true,
    },
];

interface Task {
    readonly run?: unknown;
    readonly depends?: readonly string[];
}

/** The tasks table of a `mise.toml` text, each task as far as this check reads it. */
function tasksOf(file: string, miseText: string): Record<string, Task> {
    const tasks = (parseTomlText(file, miseText) as Record<string, unknown>)[
        "tasks"
    ];
    if (tasks === null || typeof tasks !== "object")
        throw new Error(`${file}: no tasks`);
    return tasks as Record<string, Task>;
}

/** The faults of one component: no floor, a floor other than the model's, or a task that does not run the ratchet. */
function componentFaults(
    kind: Kind,
    configText: string,
    tasks: Readonly<Record<string, Task>>,
    floor: number,
    runsInCheck: boolean,
    autoUpdate = false,
): string[] {
    const faults: string[] = [];
    const found = floorOf(kind, configText);
    if (found === undefined)
        faults.push("the configuration declares no statements floor");
    else if (autoUpdate ? found < floor : found !== floor)
        faults.push(
            `the configuration floor ${String(found)} is ` +
                (autoUpdate ? "below" : "not") +
                ` the model's ${String(floor)}`,
        );
    if (autoUpdate && !/autoUpdate:\s*true/.test(configText))
        faults.push("the configuration does not set thresholds.autoUpdate");
    if (
        !autoUpdate &&
        !JSON.stringify(tasks["test-coverage"]?.run ?? "").includes(RATCHET)
    )
        faults.push("the test-coverage task does not run the ratchet");
    if (
        runsInCheck &&
        !(tasks["check"]?.depends ?? []).includes("test-coverage")
    )
        faults.push("the check task does not depend on test-coverage");
    return faults;
}

const REQUIREMENTS = join(SHARED, "requirements");

test("test_statement_coverage_has_a_floor", () => {
    const file = join(REQUIREMENTS, "statement-coverage-has-a-floor.sysml");
    const faults: string[] = [];
    for (const {
        attribute,
        kind,
        folder,
        config,
        inCheck,
        autoUpdate,
    } of COMPONENTS) {
        const { value, unit } = attributeOf(file, attribute);
        expect(unit, "a percent has no unit here").toBeUndefined();
        const base = join(MONOREPO, folder);
        faults.push(
            ...componentFaults(
                kind,
                readFileSync(join(base, config), "utf8"),
                miseTasks(
                    join(MONOREPO, folder.replace(/\/tools$/, "")),
                ) as Record<string, Task>,
                value,
                inCheck ?? true,
                autoUpdate ?? false,
            ).map((fault) => `${folder}: ${fault}`),
        );
    }
    expect(faults).toEqual([]);
});

test("test_statement_coverage_has_a_floor_detects_violation", () => {
    const mise = tasksOf(
        "mise.toml",
        `[tasks.check]\ndepends = ["test-coverage"]\n[tasks.test-coverage]\nrun = "x ${RATCHET} y"\n`,
    );
    const config = "coverage: { thresholds: { statements: 94 } }";
    expect(componentFaults("vitest", config, mise, 94, true)).toEqual([]);
    expect(componentFaults("vitest", "test: {}", mise, 94, true)).not.toEqual(
        [],
    );
    expect(componentFaults("vitest", config, mise, 95, true)).not.toEqual([]);
    expect(
        componentFaults(
            "vitest",
            config,
            tasksOf(
                "mise.toml",
                `[tasks.check]\ndepends = ["lint"]\n[tasks.test-coverage]\nrun = "${RATCHET}"\n`,
            ),
            94,
            true,
        ),
    ).not.toEqual([]);
    expect(
        componentFaults(
            "vitest",
            config,
            tasksOf(
                "mise.toml",
                '[tasks.check]\ndepends = ["test-coverage"]\n[tasks.test-coverage]\nrun = "npm"\n',
            ),
            94,
            true,
        ),
    ).not.toEqual([]);
    const python = "[tool.coverage.report]\nfail_under = 50\n";
    expect(componentFaults("pytest", python, mise, 50, false)).toEqual([]);
    expect(componentFaults("pytest", python, mise, 51, false)).not.toEqual([]);
    expect(componentFaults("pytest", "", mise, 50, false)).not.toEqual([]);
    // A floor Vitest raises itself (thresholds.autoUpdate) needs no ratchet call.
    {
        const noRatchet = tasksOf(
            "mise.toml",
            '[tasks.check]\ndepends = []\n[tasks.test-coverage]\nrun = "npm"\n',
        );
        const on =
            "coverage: { thresholds: { statements: 95, autoUpdate: true } }";
        expect(
            componentFaults("vitest", on, noRatchet, 94, false, true),
        ).toEqual([]);
        expect(
            componentFaults("vitest", on, noRatchet, 96, false, true),
        ).not.toEqual([]);
        expect(
            componentFaults(
                "vitest",
                "coverage: { thresholds: { statements: 95 } }",
                noRatchet,
                94,
                false,
                true,
            ),
        ).not.toEqual([]);
    }
});

test("test_coverage_floors_follow_the_measure", () => {
    const { value, unit } = attributeOf(
        join(REQUIREMENTS, "coverage-floors-follow-the-measure.sysml"),
        "maxPointsAboveFloor",
    );
    expect(unit).toBeUndefined();
    expect(value).toBe(SLACK);
    expect(ratchetFaults(98.41, 98)).toEqual([]);
    expect(ratchetFaults(98.0, 98)).toEqual([]);
    expect(ratchetFaults(99.0, 98)).toEqual([]);
});

test("test_coverage_floors_follow_the_measure_detects_violation", () => {
    expect(ratchetFaults(97.9, 98), "below the floor").not.toEqual([]);
    expect(ratchetFaults(99.1, 98), "a floor left behind").not.toEqual([]);
    expect(ratchetFaults(90.0, undefined), "no floor").not.toEqual([]);
});

// The ratchet of a coverage floor (requirement `coverageFloorsFollowTheMeasure`).
//
//   ratchet.ts vitest REPORT CONFIG   REPORT is the `coverage-summary.json` of istanbul (vitest, c8, nyc: `total.statements.pct`),
//                                     CONFIG its `vitest.config.*`, which holds `thresholds: { statements: N }`
//   ratchet.ts pytest REPORT CONFIG   REPORT is the JSON of coverage.py (`totals.percent_covered`),
//                                     CONFIG a TOML file with `[tool.coverage.report] fail_under`
//
// The tool of the component already fails below its floor; this adds the other half: a measure more than
// one point above the floor fails until the floor is raised in the same change. The measure and the floor
// are read by the kind of tool that wrote them; the decision is one function of the two numbers.
import { readFileSync } from "node:fs";

import {
    FileError,
    parseJsonText,
    parseTomlText,
} from "../../../core/src/index.ts";

export const SLACK = 1.0;
export const KINDS = ["vitest", "pytest"] as const;
export type Kind = (typeof KINDS)[number];

const VITEST_FLOOR = /thresholds:\s*\{\s*statements:\s*(\d+)\s*\}/;

function table(value: unknown): Record<string, unknown> | undefined {
    return value !== null && typeof value === "object" && !Array.isArray(value)
        ? (value as Record<string, unknown>)
        : undefined;
}

/** The floor the configuration declares, or undefined when it declares none. */
export function floorOf(
    kind: Kind,
    configText: string,
    file = "config",
): number | undefined {
    if (kind === "vitest") {
        const found = VITEST_FLOOR.exec(configText);
        return found?.[1] === undefined
            ? undefined
            : Number.parseInt(found[1], 10);
    }
    const value = table(
        table(table(parseTomlText(file, configText))?.["tool"])?.["coverage"],
    )?.["report"];
    const floor = table(value)?.["fail_under"];
    return typeof floor === "number" ? Math.trunc(floor) : undefined;
}

/** The share of statements the report says were run: istanbul's `total.statements.pct`, coverage.py's `totals.percent_covered`. */
export function measuredOf(
    kind: Kind,
    reportText: string,
    file = "report",
): number {
    const report = table(parseJsonText(file, reportText));
    const measured =
        kind === "vitest"
            ? table(table(report?.["total"])?.["statements"])?.["pct"]
            : table(report?.["totals"])?.["percent_covered"];
    if (typeof measured !== "number")
        throw new FileError(
            file,
            kind === "vitest"
                ? "total.statements.pct"
                : "totals.percent_covered",
            "must be a number",
        );
    return measured;
}

/** No floor, a measure below it, or a measure that left it behind by more than a point. */
export function ratchetFaults(
    measured: number,
    floor: number | undefined,
): string[] {
    if (floor === undefined) return ["no coverage floor is declared"];
    if (measured < floor)
        return [
            `coverage ${measured.toFixed(2)} is below the floor ${String(floor)}`,
        ];
    if (measured - floor > SLACK)
        return [
            `coverage ${measured.toFixed(2)} is more than ${String(SLACK)} above the floor ${String(floor)}: ` +
                `raise the floor to ${String(Math.trunc(measured))} in this change`,
        ];
    return [];
}

export function isKind(value: string | undefined): value is Kind {
    return KINDS.some((kind) => kind === value);
}

/** Reads the report and the configuration and returns the faults; the binary prints them. */
export function ratchetFiles(
    kind: Kind,
    report: string,
    config: string,
): string[] {
    return ratchetFaults(
        measuredOf(kind, readFileSync(report, "utf8"), report),
        floorOf(kind, readFileSync(config, "utf8"), config),
    );
}

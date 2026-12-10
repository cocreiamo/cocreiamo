import { join } from "node:path";

import { test } from "vitest";

import { parseYamlText } from "../../../../shared/core/src/index.ts";
import {
    byHandFaults,
    deadlineFaults,
    restoreFaults,
    type ByHandRegister,
    type Deadline,
} from "../../src/repository/registers.ts";
import { exportModel, thresholds } from "../../src/model.ts";
import { holds, rejects, specOf } from "../support.ts";
import { INFRASTRUCTURE, MONOREPO, read } from "./support.ts";

const yaml = (name: string): unknown =>
    parseYamlText(name, read(join(INFRASTRUCTURE, name)));
const deadlines = yaml("deadlines.yaml") as Deadline[];
const codenames = new Set(
    Object.keys(yaml("tenants.enc.yaml") as Record<string, unknown>).filter(
        (name) => name !== "sops",
    ),
);
const first = deadlines[0] as Deadline;
const { renew: _renew, ...withoutRenew } = first as Record<string, unknown>;

const register = specOf({
    check: (entries: readonly Deadline[]) => deadlineFaults(entries, codenames),
    conforming: deadlines,
    violating: [
        { input: [], violations: ["no deadline"] },
        {
            input: [{ ...first, expires: "soon" }],
            violations: [`${String(first.what)}: expires is not a date`],
        },
        {
            input: [{ ...first, tenant: "A Real Name" }],
            violations: [`${String(first.what)}: not the codename of a tenant`],
        },
        {
            input: [withoutRenew],
            violations: [
                `${String(first.what)}: a field is missing or unknown`,
            ],
        },
        {
            input: [
                { ...first, expires: "2999-01-01" },
                { ...first, expires: "2998-01-01" },
            ],
            violations: ["the deadlines are not listed by date"],
        },
    ],
});
test("test_deadlines_register_well_formed", holds(register));
test(
    "test_deadlines_register_well_formed_detects_violation",
    rejects(register),
);

const runbookFile = join(
    MONOREPO,
    "architecture",
    "runbooks",
    "restoring-the-status-database.md",
);
const runbook = read(runbookFile);

// The requirement theStatusHistoryIsRestorable: the window the model holds, in seconds.
const window = (): number => {
    const held = thresholds(exportModel())
        .get("theStatusHistoryIsRestorable")
        ?.get("minRestoreWindowSeconds");
    if (held === undefined || !["s", "SI::s"].includes(String(held.unit)))
        throw new Error(`unit: ${JSON.stringify(held)}`);
    return Number(held.value);
};

test("test_the_status_history_is_restorable", () => {
    const faults = restoreFaults(runbook, deadlines, window());
    if (faults.length > 0) throw new Error(faults.join("\n"));
});
test("test_the_status_history_is_restorable_detects_violation", () => {
    const week = 7 * 86400;
    for (const [text, entries, seconds] of [
        ["", deadlines, week],
        [runbook, [], week],
        [runbook, deadlines, 2 * week],
        [
            runbook.replaceAll("restore status", "restore other"),
            deadlines,
            week,
        ],
    ] as const) {
        if (restoreFaults(text, entries, seconds).length === 0)
            throw new Error("not reported");
    }
});

const byHand = yaml("configured-by-hand.yaml") as ByHandRegister;
const section = Object.keys(byHand)[0] ?? "";
const hand = specOf({
    check: byHandFaults,
    conforming: byHand,
    violating: [
        { input: {}, violations: ["the register is empty"] },
        {
            input: { ...byHand, [section]: [] },
            violations: [`${section}: empty`],
        },
        {
            input: { ...byHand, [section]: [{ what: "a setting" }] },
            violations: [`${section}: an entry does not say what and why`],
        },
        {
            input: { ...byHand, [section]: [{ what: "a setting", why: "" }] },
            violations: [`${section}: an entry does not say what and why`],
        },
    ],
});
test("test_by_hand_register_well_formed", holds(hand));
test("test_by_hand_register_well_formed_detects_violation", rejects(hand));

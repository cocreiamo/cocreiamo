// The checks of the backward trace that the sources of a requirement answer to (the form of a source;
// the particular rules of this repository are in model-sources.ts). A local copy of the rules of
// shared/mise-tasks/requirements/trace_tool.py until shared/ exports them typed.
import type { Fields } from "./sysml.ts";

export const KINDS = ["clause", "stakeholder", "decision", "adr"] as const;
type Kind = (typeof KINDS)[number];
export const UNKNOWN = "unknown";

const DECISION_ID = /^\d{4}-\d{2}-\d{2}-[a-z0-9]+(-[a-z0-9]+)*$/;
const CLAUSE_NUMBER =
    /^(([A-Za-z]\.?)?\d+(\.\d+)*(\([a-z0-9]+\))?|[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12})$/;
const ADR_NUMBER = /^\d{4}$/;
const STAKEHOLDER_ID = /^[A-Za-z0-9]+([.-][A-Za-z0-9]+)*$/;
const FIELD_OF_KIND: Record<Kind, readonly string[]> = {
    clause: ["standard", "clause"],
    stakeholder: ["stakeholder"],
    decision: ["decision"],
    adr: ["adr"],
};
const ALL_FIELDS = [
    "kind",
    "standard",
    "clause",
    "stakeholder",
    "decision",
    "adr",
];

const isKind = (kind: string | undefined): kind is Kind =>
    (KINDS as readonly (string | undefined)[]).includes(kind);

/** The faults of the sources: {requirement: [{field: value}]}; `adrs` is the set of the ADR numbers, or undefined when there is none to look in. */
export function sourceFaults(
    requirements: ReadonlySet<string>,
    found: ReadonlyMap<string, readonly Fields[]>,
    adrs?: ReadonlySet<string>,
): string[] {
    const faults: string[] = [];
    for (const requirement of [...requirements].toSorted()) {
        const held = found.get(requirement) ?? [];
        if (held.length === 0)
            faults.push(
                `${requirement}: no source (kind clause, stakeholder or decision)`,
            );
        for (const source of held) {
            const kind = source["kind"];
            if (!isKind(kind)) {
                faults.push(
                    `${requirement}: source kind '${String(kind)}' is not one of ${KINDS.join(", ")}`,
                );
                continue;
            }
            const needed = FIELD_OF_KIND[kind];
            for (const [field, value] of Object.entries(source).toSorted(
                ([a], [b]) => a.localeCompare(b),
            ))
                if (
                    value !== undefined &&
                    value !== "" &&
                    ALL_FIELDS.includes(field) &&
                    field !== "kind" &&
                    !needed.includes(field)
                )
                    faults.push(
                        `${requirement}: a ${kind} source sets ${field}`,
                    );
            for (const field of needed)
                if (!source[field])
                    faults.push(
                        `${requirement}: a ${kind} source has no ${field}`,
                    );
            const clause = source["clause"];
            if (kind === "clause" && clause && !CLAUSE_NUMBER.test(clause))
                faults.push(
                    `${requirement}: clause '${clause}' is not a clause number (never the text of a clause)`,
                );
            const stakeholder = source["stakeholder"];
            if (
                kind === "stakeholder" &&
                stakeholder &&
                !STAKEHOLDER_ID.test(stakeholder)
            )
                faults.push(
                    `${requirement}: stakeholder '${stakeholder}' is not an id`,
                );
            const adr = source["adr"];
            if (kind === "adr" && adr && !ADR_NUMBER.test(adr))
                faults.push(
                    `${requirement}: adr '${adr}' is not an ADR number (four digits)`,
                );
            else if (
                kind === "adr" &&
                adr &&
                adrs !== undefined &&
                !adrs.has(adr)
            )
                faults.push(
                    `${requirement}: adr ${adr} is not an ADR of this repository`,
                );
            const decision = source["decision"];
            if (
                kind === "decision" &&
                decision &&
                decision !== UNKNOWN &&
                !DECISION_ID.test(decision)
            )
                faults.push(
                    `${requirement}: decision '${decision}' is not a decision id (yyyy-mm-dd-slug)`,
                );
        }
    }
    for (const requirement of [...found.keys()].toSorted())
        if (!requirements.has(requirement))
            faults.push(
                `${requirement}: a source on something that is not a requirement`,
            );
    return faults;
}

/** Each verification verifies at least one requirement, and each is one of the model. */
export function verificationFaults(
    found: ReadonlyMap<string, ReadonlySet<string>>,
    names: ReadonlySet<string>,
): string[] {
    const faults: string[] = [];
    for (const [verification, targets] of [...found].toSorted(([a], [b]) =>
        a.localeCompare(b),
    )) {
        if (targets.size === 0)
            faults.push(`${verification}: verifies no requirement`);
        for (const target of [...targets].toSorted())
            if (!names.has(target))
                faults.push(
                    `${verification}: verifies ${target}, which is not a requirement`,
                );
    }
    return faults;
}

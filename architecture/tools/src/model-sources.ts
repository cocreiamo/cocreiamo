// The backward trace of the requirements of model/, read from the JSON export of the SysML v2 Pilot
// Implementation. The form of a source is judged by trace.ts; this file adds what is particular to
// this repository: a decision source names a file of decisions/, a stakeholder source names a
// requirement of this model, a clause source has an applicability with a rationale, and every
// requirement is verified.
import {
    sourceFaults as formFaults,
    UNKNOWN,
    verificationFaults,
} from "../../../shared/core/src/trace.ts";
import type { Marker as Fields } from "../../../shared/core/src/trace.ts";
import {
    identifier,
    isRequirement,
    metadataFields,
    requirementNames,
    sources as sourcesOf,
    verifications,
} from "../../../shared/core/src/sysml.ts";
import type { Model } from "../../../shared/core/src/sysml.ts";

/** The identifiers of the requirements of the model. */
function requirementIdentifiers(model: Model): Set<string> {
    const names = new Set<string>();
    for (const element of model.values()) {
        const name = identifier(element);
        if (isRequirement(model, element) && name !== undefined)
            names.add(name);
    }
    return names;
}

/** The four kinds of ApplicabilityKind of shared/requirements/traceability.sysml. */
export const APPLICABILITIES = [
    "applies",
    "tailored",
    "notApplicable",
    "toDecide",
];

type Sources = ReadonlyMap<string, readonly Fields[]>;
type Marks = ReadonlyMap<string, Fields>;

/** {requirement: fields} of every requirement marked once with `@<metadata>`. */
export function marks(model: Model, metadata: string): Map<string, Fields> {
    const found = new Map<string, Fields>();
    for (const [name, held] of metadataFields(model, metadata))
        if (held[0] !== undefined) found.set(name, held[0]);
    return found;
}

/** What is wrong with the trace of `names`, one line each; a function of its arguments only. */
export function sourceFaults(
    names: ReadonlySet<string>,
    sources: Sources,
    applicabilities: Marks,
    verified: ReadonlySet<string>,
    decisionIds: ReadonlySet<string>,
): string[] {
    const faults = formFaults(names, sources).faults;
    for (const name of [...names].toSorted()) {
        for (const source of sources.get(name) ?? []) {
            const kind = source["kind"];
            if (kind === "decision" && source["decision"] !== UNKNOWN) {
                if (!decisionIds.has(source["decision"] ?? ""))
                    faults.push(
                        `${name}: no file decisions/${source["decision"]}.md`,
                    );
            } else if (
                kind === "stakeholder" &&
                !names.has(source["stakeholder"] ?? "")
            ) {
                faults.push(
                    `${name}: no stakeholder requirement '${source["stakeholder"]}'`,
                );
            } else if (kind === "clause") {
                const applicability = applicabilities.get(name) ?? {};
                if (
                    !APPLICABILITIES.includes(
                        applicability["applicability"] ?? "",
                    )
                )
                    faults.push(
                        `${name}: a clause source needs an applicability`,
                    );
                else if ((applicability["rationale"] ?? "").trim() === "")
                    faults.push(`${name}: an applicability needs a rationale`);
            }
        }
        if (!verified.has(name)) faults.push(`${name}: nothing verifies it`);
    }
    return faults;
}

/** The faults of a whole model; `decisionIds` are the stems of the files of decisions/. */
export function modelFaults(
    model: Model,
    decisionIds: ReadonlySet<string>,
): string[] {
    const found = verifications(model);
    const verified = new Set([...found.values()].flatMap((set) => [...set]));
    return [
        ...sourceFaults(
            requirementIdentifiers(model),
            sourcesOf(model),
            marks(model, "Applicability"),
            verified,
            decisionIds,
        ),
        ...verificationFaults(found, requirementNames(model)),
    ];
}

/** The compliance matrix, a markdown table per standard; a view, never edited by hand. */
export function matrixText(
    sources: Sources,
    applicabilities: Marks,
    examples: Marks,
): string {
    const rows = new Map<string, { name: string; source: Fields }[]>();
    for (const [name, held] of sources)
        for (const source of held)
            if (source["kind"] === "clause") {
                const standard = source["standard"] ?? "";
                rows.set(standard, [
                    ...(rows.get(standard) ?? []),
                    { name, source },
                ]);
            }
    const lines: string[] = [];
    for (const standard of [...rows.keys()].toSorted()) {
        lines.push(
            `## ${standard}`,
            "",
            "| Clause | Applies? | Requirement | Example |",
            "| --- | --- | --- | --- |",
        );
        const sorted = (rows.get(standard) ?? []).toSorted((a, b) =>
            (a.source["clause"] ?? "").localeCompare(
                b.source["clause"] ?? "",
                "en",
                {
                    numeric: false,
                },
            ),
        );
        for (const { name, source } of sorted)
            lines.push(
                `| ${source["clause"]} | ${applicabilities.get(name)?.["applicability"]} | ${name} | ${examples.has(name) ? "yes" : ""} |`,
            );
        lines.push("");
    }
    return lines.join("\n");
}

/** The paths of the markdown files that hold a copy of the matrix: it is printed by `model:matrix`, never kept. */
export function copiesOfTheMatrix(
    files: ReadonlyMap<string, string>,
): string[] {
    const header = "| Clause | Applies? | Requirement | Example |";
    return [...files]
        .filter(([, text]) => text.includes(header))
        .map(([path]) => path);
}

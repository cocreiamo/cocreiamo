// A view of the requirements of a repository (requirements/requirements-model.md, rule 15).
//
// Renders the requirements of the model into one Markdown document, grouped by type (functional,
// quality, constraint, interface, and those with no type), each with its statement, rationale,
// sources, verifications, priority and risk. `--item strs` keeps the stakeholder requirements (the
// files under `--stakeholder-dir`), `--item syrs` (the default) the others. The view is generated
// from the model and never edited; it is written to `.cache/views/<item>.md` unless `--output` says
// otherwise.
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";

import { normalise } from "./language.ts";
import {
    characteristics,
    exportModel,
    namesInDirectory,
    requirementDocs,
    sources,
    verifications,
} from "../../../core/src/sysml.ts";

export type Fields = Readonly<Record<string, string | null | undefined>>;

const GROUPS: readonly (readonly [string | null, string])[] = [
    ["functional", "Functional requirements"],
    ["quality", "Quality requirements"],
    ["constraint", "Constraints"],
    ["interface", "Interface requirements"],
    [null, "Requirements with no type"],
];
export const ITEMS = {
    syrs: "System requirements specification (view)",
    strs: "Stakeholder requirements specification (view)",
} as const;
export type Item = keyof typeof ITEMS;

export function describeSource(source: Fields): string {
    const kind = source["kind"] ?? null;
    if (kind === "clause")
        return `${source["standard"]} clause ${source["clause"]}`;
    return `${kind} ${kind === null ? null : source[kind]}`;
}

const first = (held: readonly Fields[] | undefined): Fields => held?.[0] ?? {};

/** The Markdown of the requirements and their statements, with their sources, attributes and the verifications. A function of its inputs. */
export function render(
    title: string,
    docs: ReadonlyMap<string, string>,
    foundSources: ReadonlyMap<string, readonly Fields[]>,
    foundAttributes: ReadonlyMap<string, readonly Fields[]>,
    foundVerifications: ReadonlyMap<string, ReadonlySet<string>>,
): string {
    const verifiedBy = new Map<string, string[]>();
    for (const [verification, targets] of foundVerifications)
        for (const target of targets)
            verifiedBy.set(target, [
                ...(verifiedBy.get(target) ?? []),
                verification,
            ]);
    const lines = [
        `# ${title}`,
        "",
        `Generated from the requirements model; do not edit. Requirements: ${docs.size}.`,
        "",
    ];
    for (const [kind, heading] of GROUPS) {
        const members = [...docs.keys()]
            .filter(
                (r) => (first(foundAttributes.get(r))["type"] ?? null) === kind,
            )
            .toSorted();
        if (members.length === 0) continue;
        lines.push(`## ${heading}`, "");
        for (const requirement of members) {
            const fields = first(foundAttributes.get(requirement));
            lines.push(
                `### ${requirement}`,
                "",
                normalise(docs.get(requirement) ?? "") || "(no statement)",
                "",
            );
            const rows: [string, string | null | undefined][] = [
                ["Rationale", fields["rationale"]],
                [
                    "Sources",
                    (foundSources.get(requirement) ?? [])
                        .map(describeSource)
                        .join("; "),
                ],
                [
                    "Verified by",
                    (verifiedBy.get(requirement) ?? []).toSorted().join(", "),
                ],
                ["Priority", fields["priority"]],
                ["Risk", fields["risk"]],
            ];
            for (const [name, value] of rows)
                if (value) lines.push(`- ${name}: ${value}`);
            lines.push("");
        }
    }
    return `${lines.join("\n").trimEnd()}\n`;
}

/** The requirements of the item: the stakeholder ones, or the others. */
export function select(
    docs: ReadonlyMap<string, string>,
    stakeholders: ReadonlySet<string>,
    item: Item,
): Map<string, string> {
    const wanted = item === "strs";
    return new Map([...docs].filter(([r]) => stakeholders.has(r) === wanted));
}

export function run(
    root: string,
    modelDir: string,
    item: Item,
    stakeholderDir: string,
    title: string | undefined,
    output: string | undefined,
): number {
    const model = exportModel(modelDir, { root });
    const docs = select(
        requirementDocs(model),
        namesInDirectory(root, stakeholderDir),
        item,
    );
    const text = render(
        title ?? ITEMS[item],
        docs,
        sources(model),
        characteristics(model),
        verifications(model),
    );
    const path =
        output === undefined
            ? join(root, ".cache", "views", `${item}.md`)
            : resolve(output);
    mkdirSync(dirname(path), { recursive: true });
    writeFileSync(path, text);
    console.log(`requirements:view: wrote ${path} (${docs.size} requirements)`);
    return 0;
}

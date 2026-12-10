// The requirements of requirements/ read through the JSON export of the SysML v2 Pilot Implementation,
// never by parsing the text of the model ourselves.
import { readFileSync } from "node:fs";
import { join } from "node:path";

import { capture } from "../../../shared/core/src/index.ts";
import { MONOREPO } from "./paths.ts";

export interface Element {
    readonly "@id": string;
    readonly "@type": string;
    readonly declaredName?: string;
    readonly declaredShortName?: string;
    readonly owner?: { readonly "@id": string };
    readonly operator?: string;
    readonly value?: unknown;
    readonly [key: string]: unknown;
}

export type Model = ReadonlyMap<string, Element>;

interface Reference {
    readonly "@id": string;
}

/** The elements of an export, by id (an element may sit in a `payload`). */
export function modelOf(exported: readonly unknown[]): Model {
    const elements = new Map<string, Element>();
    for (const entry of exported) {
        const record = entry as { payload?: Element } & Element;
        const element = record.payload ?? record;
        elements.set(element["@id"], element);
    }
    return elements;
}

/** The model of `//infrastructure:model_export`, which Bazel caches by the content of the files. */
export function exportModel(): Model {
    capture(
        "bazelisk",
        [
            "build",
            "--noshow_progress",
            "--ui_event_filters=-info",
            "//infrastructure:model_export",
        ],
        { cwd: MONOREPO },
    );
    const path = join(
        MONOREPO,
        "bazel-bin",
        "infrastructure",
        "model_export.json",
    );
    return modelOf(JSON.parse(readFileSync(path, "utf8")) as unknown[]);
}

function refs(element: Element, key: string): Reference[] {
    const value = element[key];
    return Array.isArray(value) ? (value as Reference[]) : [];
}

export function relationships(
    model: Model,
    element: Element,
    kind: string,
): Element[] {
    return refs(element, "ownedRelationship")
        .map((ref) => model.get(ref["@id"]))
        .filter((r): r is Element => r !== undefined && r["@type"] === kind);
}

export function children(
    model: Model,
    element: Element,
    kind?: string,
): Element[] {
    const found: Element[] = [];
    for (const ref of refs(element, "ownedRelationship")) {
        const relationship = model.get(ref["@id"]);
        if (relationship === undefined) continue;
        if (kind !== undefined && relationship["@type"] !== kind) continue;
        for (const child of refs(relationship, "ownedRelatedElement")) {
            const found1 = model.get(child["@id"]);
            if (found1 !== undefined) found.push(found1);
        }
    }
    return found;
}

function target(
    model: Model,
    relationship: Element,
    key: string,
): Element | undefined {
    const ref = relationship[key] as Reference | undefined;
    return ref === undefined ? undefined : model.get(ref["@id"]);
}

/** The feature a `verify x` or `verify x.y` refers to, if any. */
export function referenced(
    model: Model,
    element: Element,
): Element | undefined {
    for (const subsetting of relationships(
        model,
        element,
        "ReferenceSubsetting",
    )) {
        const feature = target(model, subsetting, "referencedFeature");
        if (feature === undefined) return undefined;
        const chain = relationships(model, feature, "FeatureChaining");
        const last = chain.at(-1);
        if (last !== undefined) return target(model, last, "chainingFeature");
        return feature;
    }
    return undefined;
}

/** How a requirement is addressed: its short name (the legacy R<n>) or its name. */
export function identifier(element: Element): string | undefined {
    return element.declaredShortName || element.declaredName || undefined;
}

export function isRequirement(model: Model, element: Element): boolean {
    return (
        element["@type"] === "RequirementUsage" &&
        identifier(element) !== undefined &&
        referenced(model, element) === undefined
    );
}

/** The verification definitions of the model, by name, with the ids of what each verifies. */
export function verifications(model: Model): Map<string, Set<string>> {
    const found = new Map<string, Set<string>>();
    for (const element of model.values()) {
        if (element["@type"] !== "VerificationCaseDefinition") continue;
        const targets = new Set<string>();
        for (const objective of children(model, element, "ObjectiveMembership"))
            for (const verify of children(
                model,
                objective,
                "RequirementVerificationMembership",
            )) {
                const feature = referenced(model, verify);
                if (feature !== undefined) targets.add(feature["@id"]);
            }
        found.set(element.declaredName ?? "", targets);
    }
    return found;
}

export const MOMENTS = ["commit", "review", "promotion", "runtime"] as const;

/** For each marker of the model: the element it sits on and the moments it names. */
export function moments(
    model: Model,
): { owner: Element; named: Set<string> }[] {
    const values = new Map<string, string>();
    for (const e of model.values())
        if (e["@type"] === "EnumerationUsage" && e.declaredName !== undefined)
            values.set(e["@id"], e.declaredName);

    function named(element: Element, seen: Set<string>): Set<string> {
        const found = new Set<string>();
        for (const [key, value] of Object.entries(element)) {
            for (const item of Array.isArray(value) ? value : [value]) {
                if (
                    item === null ||
                    typeof item !== "object" ||
                    !("@id" in item)
                )
                    continue;
                const id = (item as Reference)["@id"];
                const moment = values.get(id);
                const next = model.get(id);
                if (moment !== undefined) found.add(moment);
                else if (
                    (key === "ownedRelationship" ||
                        key === "ownedRelatedElement") &&
                    next !== undefined &&
                    !seen.has(id)
                ) {
                    seen.add(id);
                    for (const m of named(next, seen)) found.add(m);
                }
            }
        }
        return found;
    }

    function marker(element: Element): boolean {
        const typing = relationships(model, element, "FeatureTyping")[0];
        const type =
            typing === undefined ? undefined : target(model, typing, "type");
        return type?.declaredName === "FitnessFunction";
    }

    const found: { owner: Element; named: Set<string> }[] = [];
    for (const element of model.values()) {
        if (element["@type"] !== "MetadataUsage" || !marker(element)) continue;
        const owner =
            element.owner === undefined
                ? undefined
                : model.get(element.owner["@id"]);
        if (owner !== undefined)
            found.push({ owner, named: named(element, new Set()) });
    }
    return found;
}

const LITERALS = new Set(["LiteralInteger", "LiteralRational"]);

function boundValue(model: Model, feature: Element): Element | undefined {
    return children(model, feature, "FeatureValue")[0];
}

/** (value, unit) of a literal `180` or `180 [s]`; undefined for anything else. */
function quantity(
    model: Model,
    expression: Element | undefined,
): [unknown, string | null] | undefined {
    if (expression === undefined) return undefined;
    if (LITERALS.has(expression["@type"])) return [expression.value, null];
    if (
        expression["@type"] === "OperatorExpression" &&
        expression.operator === "["
    ) {
        const [number, unit] = children(
            model,
            expression,
            "ParameterMembership",
        ).map((p) => boundValue(model, p));
        if (
            number === undefined ||
            !LITERALS.has(number["@type"]) ||
            unit === undefined
        )
            return undefined;
        const membership = relationships(model, unit, "Membership")[0];
        const unitElement =
            membership === undefined
                ? undefined
                : target(model, membership, "memberElement");
        if (unitElement === undefined) return undefined;
        return [
            number.value,
            unitElement.declaredShortName ?? unitElement.declaredName ?? null,
        ];
    }
    return undefined;
}

/** {requirement short name: {threshold name: [value, unit]}}: the attributes of a requirement bound to a literal. */
export function thresholds(
    model: Model,
): Map<string, Map<string, [unknown, string | null]>> {
    const found = new Map<string, Map<string, [unknown, string | null]>>();
    for (const requirement of model.values()) {
        const id = identifier(requirement);
        if (requirement["@type"] !== "RequirementUsage" || id === undefined)
            continue;
        const values = new Map<string, [unknown, string | null]>();
        for (const attribute of children(
            model,
            requirement,
            "FeatureMembership",
        )) {
            if (attribute["@type"] !== "AttributeUsage") continue;
            const bound = boundValue(model, attribute);
            const amount = quantity(model, bound);
            if (amount !== undefined)
                values.set(attribute.declaredName ?? "", amount);
        }
        if (values.size > 0) found.set(id, values);
    }
    return found;
}

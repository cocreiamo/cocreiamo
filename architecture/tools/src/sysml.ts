// The reading of a requirements model through the JSON export of the SysML v2 Pilot Implementation,
// never by parsing the text of a model. Only what the checks of architecture/ need: the elements by
// id, the requirements, their verifications and the values of the markers (`@Source`, `@Applicability`).
// A local copy of the reader of shared/ (checkpoint: one typed reader in shared/core would replace it).
import { readFileSync } from "node:fs";

interface Reference {
    readonly "@id": string;
}

export interface Element {
    readonly "@id": string;
    readonly "@type": string;
    readonly declaredName?: string;
    readonly declaredShortName?: string;
    readonly body?: string;
    readonly value?: string;
    readonly owner?: Reference;
    readonly ownedRelationship?: readonly Reference[];
    readonly ownedRelatedElement?: readonly Reference[];
    readonly referencedFeature?: Reference;
    readonly redefinedFeature?: Reference;
    readonly memberElement?: Reference;
    readonly type?: Reference;
}

export type Model = ReadonlyMap<string, Element>;

/** The elements of an export by id; an element may be wrapped in a `payload`. */
export function modelOf(exported: readonly unknown[]): Model {
    const elements = exported.map(
        (entry) =>
            ((entry as { payload?: unknown }).payload ?? entry) as Element,
    );
    return new Map(elements.map((element) => [element["@id"], element]));
}

export function readModel(file: string): Model {
    return modelOf(JSON.parse(readFileSync(file, "utf8")) as unknown[]);
}

export function relationships(
    model: Model,
    element: Element,
    kind: string,
): Element[] {
    return (element.ownedRelationship ?? [])
        .map((ref) => model.get(ref["@id"]))
        .filter(
            (found): found is Element =>
                found !== undefined && found["@type"] === kind,
        );
}

export function children(
    model: Model,
    element: Element,
    kind?: string,
): Element[] {
    const found: Element[] = [];
    for (const ref of element.ownedRelationship ?? []) {
        const relationship = model.get(ref["@id"]);
        if (
            relationship === undefined ||
            (kind !== undefined && relationship["@type"] !== kind)
        )
            continue;
        for (const child of relationship.ownedRelatedElement ?? []) {
            const member = model.get(child["@id"]);
            if (member !== undefined) found.push(member);
        }
    }
    return found;
}

/** The feature a `verify x` refers to, if any. */
export function referenced(
    model: Model,
    element: Element,
): Element | undefined {
    const subsetting = relationships(model, element, "ReferenceSubsetting")[0];
    const id = subsetting?.referencedFeature?.["@id"];
    return id === undefined ? undefined : model.get(id);
}

/** How a requirement is addressed: its short name (the legacy form) or its name. */
export function identifier(element: Element): string | undefined {
    return element.declaredShortName ?? element.declaredName;
}

function isRequirement(model: Model, element: Element): boolean {
    return (
        element["@type"] === "RequirementUsage" &&
        identifier(element) !== undefined &&
        referenced(model, element) === undefined
    );
}

/** The identifiers of the requirements of the model. */
export function requirementIdentifiers(model: Model): Set<string> {
    const names = new Set<string>();
    for (const element of model.values()) {
        const name = identifier(element);
        if (isRequirement(model, element) && name !== undefined)
            names.add(name);
    }
    return names;
}

/** Every name a requirement is addressed by: its name and its short name. */
export function requirementNames(model: Model): Set<string> {
    const names = new Set<string>();
    for (const element of model.values()) {
        if (!isRequirement(model, element)) continue;
        for (const name of [element.declaredName, element.declaredShortName])
            if (name !== undefined && name !== "") names.add(name);
    }
    return names;
}

/** {verification name: the identifiers of the requirements it verifies}. */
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
                const target = referenced(model, verify);
                const name =
                    target === undefined ? undefined : identifier(target);
                if (name !== undefined) targets.add(name);
            }
        found.set(element.declaredName ?? "", targets);
    }
    return found;
}

function typeName(model: Model, element: Element): string | undefined {
    const typing = relationships(model, element, "FeatureTyping")[0];
    const id = typing?.type?.["@id"];
    return id === undefined ? undefined : model.get(id)?.declaredName;
}

function featureValue(model: Model, feature: Element): string | undefined {
    const value = children(model, feature, "FeatureValue")[0];
    if (value === undefined) return undefined;
    if (value["@type"] === "LiteralString") return value.value;
    const membership = relationships(model, value, "Membership")[0];
    const id = membership?.memberElement?.["@id"];
    return id === undefined ? undefined : model.get(id)?.declaredName;
}

export type Fields = Record<string, string | undefined>;

/** {identifier: [{field: value}]}: one record for every `@<metadata>` of a requirement. */
export function metadataFields(
    model: Model,
    metadata: string,
): Map<string, Fields[]> {
    const found = new Map<string, Fields[]>();
    for (const usage of model.values()) {
        if (
            usage["@type"] !== "MetadataUsage" ||
            typeName(model, usage) !== metadata
        )
            continue;
        const ownerId = usage.owner?.["@id"];
        const owner = ownerId === undefined ? undefined : model.get(ownerId);
        const name = owner === undefined ? undefined : identifier(owner);
        if (owner?.["@type"] !== "RequirementUsage" || name === undefined)
            continue;
        const fields: Fields = {};
        for (const feature of children(model, usage, "FeatureMembership")) {
            const redefinition = relationships(
                model,
                feature,
                "Redefinition",
            )[0];
            const id = redefinition?.redefinedFeature?.["@id"];
            const redefined = id === undefined ? undefined : model.get(id);
            if (redefined?.declaredName !== undefined)
                fields[redefined.declaredName] = featureValue(model, feature);
        }
        found.set(name, [...(found.get(name) ?? []), fields]);
    }
    return found;
}

/** The `@Source` markers of the requirements. */
export function sources(model: Model): Map<string, Fields[]> {
    return metadataFields(model, "Source");
}

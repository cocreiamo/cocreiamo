// The requirements of requirements/ are read by the shared reader of the SysML export
// (shared/core/src/sysml.ts); what is here is only what this folder alone asks of it: where the export is,
// and the moments a fitness function names.
import {
    exportModel as exportSharedModel,
    relationships,
    type Element,
    type Model,
} from "../../../shared/core/src/sysml.ts";
import { INFRASTRUCTURE } from "./paths.ts";

export {
    children,
    identifier,
    isRequirement,
    referenced,
    thresholds,
    verifications,
    type Element,
    type Model,
} from "../../../shared/core/src/sysml.ts";

/** The model of `//infrastructure:model_export`, which Bazel caches by the content of the files. */
export function exportModel(): Model {
    return exportSharedModel(null, { root: INFRASTRUCTURE });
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
                const id = (item as { "@id": string })["@id"];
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
        const ref = typing?.type;
        const type = ref === undefined ? undefined : model.get(ref["@id"]);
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

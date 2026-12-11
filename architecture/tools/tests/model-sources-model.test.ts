// The trace of a small hand-built model, in the shape of the export of the SysML v2 Pilot: which
// requirements it holds, the markers read from it, and the faults of the whole model.
import { expect, test } from "vitest";

import type { Element, Model } from "../../../shared/core/src/sysml.ts";
import { marks, modelFaults } from "../src/model-sources.ts";

const ref = (id: string) => ({ "@id": id });

/** One requirement `R1` (named `aRequirement`) marked `@Applicability { applicability = "applies"; }`. */
function model(withMarker: boolean): Model {
    const elements: Element[] = [
        {
            "@id": "r",
            "@type": "RequirementUsage",
            declaredShortName: "R1",
            declaredName: "aRequirement",
        },
        { "@id": "other", "@type": "PartUsage", declaredName: "notOne" },
    ];
    if (withMarker)
        elements.push(
            {
                "@id": "def",
                "@type": "MetadataDefinition",
                declaredName: "Applicability",
            },
            { "@id": "typing", "@type": "FeatureTyping", type: ref("def") },
            {
                "@id": "m",
                "@type": "MetadataUsage",
                owner: ref("r"),
                ownedRelationship: [ref("typing"), ref("member")],
            },
            {
                "@id": "member",
                "@type": "FeatureMembership",
                ownedRelatedElement: [ref("feature")],
            },
            {
                "@id": "feature",
                "@type": "ReferenceUsage",
                ownedRelationship: [ref("redefinition"), ref("value")],
            },
            {
                "@id": "redefinition",
                "@type": "Redefinition",
                redefinedFeature: ref("field"),
            },
            {
                "@id": "field",
                "@type": "ReferenceUsage",
                declaredName: "applicability",
            },
            {
                "@id": "value",
                "@type": "FeatureValue",
                ownedRelatedElement: [ref("literal")],
            },
            { "@id": "literal", "@type": "LiteralString", value: "applies" },
        );
    return new Map(elements.map((e) => [e["@id"], e]));
}

test("a marker is read as the fields it sets, by the requirement it is on", () => {
    expect([...marks(model(true), "Applicability")]).toEqual([
        ["R1", { applicability: "applies" }],
    ]);
});

test("a requirement with no marker has no entry and another marker is not read", () => {
    expect(marks(model(false), "Applicability").size).toBe(0);
    expect(marks(model(true), "Example").size).toBe(0);
});

test("a requirement of the model with no source and no verification is a fault of each", () => {
    expect(modelFaults(model(false), new Set())).toEqual([
        "R1: no source (kind clause, stakeholder or decision)",
        "R1: nothing verifies it",
    ]);
});

package TheComponentsOfComplianceArePublishedFromTheModel {
    private import Shared::*;
    private import Traceability::*;

    requirement theComponentsOfComplianceArePublishedFromTheModel {
        doc /* The compliance tools shall write, from the model alone and where it
             * is read, the page that lists every component of compliance by level
             * (the organization, the platform, the projects) and every kind of
             * evidence the controls use, and the page shall list every component of
             * the model. The page is never committed, so it cannot drift from the
             * model; a committed copy is refused by the register of committed
             * generated files (aGeneratedFileIsNotEditedByTwoChanges). */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::quality; rationale = "A reader from outside, an auditor too, reads the components from a page that cannot drift from the model."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy theComponentsOfComplianceArePublishedFromTheModel by toolchain;

    verification def test_the_components_of_compliance_are_published_from_the_model {
        subject tools : Toolchain;
        objective { verify theComponentsOfComplianceArePublishedFromTheModel; }
    }
}

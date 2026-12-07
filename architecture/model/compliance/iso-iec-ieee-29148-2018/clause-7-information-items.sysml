/* ISO/IEC/IEEE 29148:2018, clause 7, in the organization's words.
 *
 * Evidence: Requirement requirementViewIsGeneratedFromTheModel (mise run requirements:view, strs and syrs); rule 15 of the requirements model.
 * Gap: None: the views exist for the stakeholder and system requirements; the content missing from them is listed under 9.
 */
package Iso29148Clause7 {
    private import Traceability::*;
    private import Structure::*;

    requirement requirementSpecificationsAreProducedAsViews {
        doc /* The organization shall produce the business, stakeholder, system and software requirements specifications as information items, in a form that gives each required content item its own heading. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "7"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 7 (applicability: tailored). The founder approved this wording on 2026-12-06 (decision 2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The clause itself allows a model repository, and rule 15 of the requirements model makes a specification a generated view of the model that is never written by hand. The content of the views is judged in clause 9."; }
        subject organization : Organization;
    }

    verification def inspection_requirement_specifications_are_produced_as_views {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify requirementSpecificationsAreProducedAsViews; }
    }
}

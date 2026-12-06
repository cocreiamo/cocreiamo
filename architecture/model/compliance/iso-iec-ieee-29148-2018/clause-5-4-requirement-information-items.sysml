/* ISO/IEC/IEEE 29148:2018, clause 5.4, in the organization's words.
 *
 * Evidence: strategy/vision.md, business-model.md, principles.md, gap-analysis.md; model/stakeholder/; mise run requirements:view.
 * Gap: None: the mapping is stated here; the missing content is listed under 9.3 to 9.6.
 */
package Iso29148Clause54 {
    private import Traceability::*;
    private import Structure::*;

    requirement requirementRecordsMapToTheFourSpecifications {
        doc /* The organization shall say which of its records stand for the business, stakeholder, system and software requirements specifications. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.4"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 5.4 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The four are records and views, not documents. The business requirements are the vision, the business model and the principles of strategy/; the stakeholder requirements are model/stakeholder/ (view --item strs); the system requirements are the requirements of each repository (view --item syrs); the software requirements are those of the services, which is the same view per folder."; }
        subject organization : Organization;
    }

    verification def inspection_requirement_records_map_to_the_four_specifications {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify requirementRecordsMapToTheFourSpecifications; }
    }
}

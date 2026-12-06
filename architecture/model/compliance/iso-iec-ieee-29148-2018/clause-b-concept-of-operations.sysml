/* ISO/IEC/IEEE 29148:2018, clause B.2, in the organization's words.
 *
 * Evidence: None needed; the annex is informative.
 * Gap: None: not applicable.
 */
package Iso29148AnnexB {
    private import Traceability::*;
    private import Structure::*;

    requirement conceptOfOperationsIsGuidance {
        doc /* The organization shall use the guidance on a concept of operations as help when it writes its organization-level concept. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "B.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause B.2 (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "The annex is informative and has no provision to meet. The organization-level concept is the vision and the operating model, and what they lack is judged under the operational concept of annex A."; }
        subject organization : Organization;
    }

    verification def inspection_concept_of_operations_is_guidance {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify conceptOfOperationsIsGuidance; }
    }
}

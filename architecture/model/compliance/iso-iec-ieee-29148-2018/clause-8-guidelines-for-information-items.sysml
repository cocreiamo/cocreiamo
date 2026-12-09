/* ISO/IEC/IEEE 29148:2018, clause 8, in the organization's words.
 *
 * Evidence: None needed; the clause carries no provision.
 * Gap: None: not applicable.
 */
package Iso29148Clause8 {
    private import Traceability::*;
    private import Structure::*;

    requirement outlinesOfSpecificationsAreGuidance {
        doc /* The organization shall use the example outlines of the specifications only as guidance for the content that clause 9 requires. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "8"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 8 (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "The clause is guidance with example outlines and carries no provision of its own. The content is required by clause 9, judged below, and the form of the views is the model's."; }
        subject organization : Organization;
    }

    verification def inspection_outlines_of_specifications_are_guidance {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify outlinesOfSpecificationsAreGuidance; }
    }
}

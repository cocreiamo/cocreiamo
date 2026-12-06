/* ISO/IEC/IEEE 29148:2018, clause 4.2, in the organization's words.
 *
 * Evidence: None needed; the claim is the tailored one of 4.5.
 * Gap: None: not applicable.
 */
package Iso29148Clause42 {
    private import Traceability::*;
    private import Structure::*;

    requirement fullConformanceIsNotClaimed {
        doc /* The organization shall claim full conformance to the requirements-engineering standard only when it meets every provision of the standard without tailoring. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "4.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 4.2 (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "Full conformance is not claimed: the claim is tailored (clause 4.5), by outcomes and by the content of the information items, as for 12207:2026. A full claim would need every content item of clause 9 and the annexes, including those that serve no purpose for one person and agents."; }
        subject organization : Organization;
    }

    verification def inspection_full_conformance_is_not_claimed {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify fullConformanceIsNotClaimed; }
    }
}

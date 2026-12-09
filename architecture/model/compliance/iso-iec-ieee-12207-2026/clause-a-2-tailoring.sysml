/* ISO/IEC/IEEE 12207:2026, clause A.2 (the tailoring process of Annex A), in the organization's words.
 *
 * Evidence: decisions conformance-lives-in-compliance-profiles and iso-12207-is-claimed-tailored-by-outcomes; this directory (one file per process).
 * Gap: None: the tailoring decision is recorded and each tailored process says what it leaves out.
 */
package Iso12207AnnexA2 {
    private import Traceability::*;
    private import Structure::*;

    requirement tailoringProcess {
        doc /* The organization shall tailor the standard on purpose: record the circumstances that influence it, consult the affected parties, decide, and mark the outcomes that do not apply. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "A.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause A.2 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Needed to make a tailored claim."; }
        subject organization : Organization;
    }

    verification def inspection_tailoring_process {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify tailoringProcess; }
    }
}

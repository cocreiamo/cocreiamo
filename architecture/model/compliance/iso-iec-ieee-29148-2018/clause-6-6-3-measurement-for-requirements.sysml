/* ISO/IEC/IEEE 29148:2018, clause 6.6.3, in the organization's words.
 *
 * Evidence: metrics/ (the series of the way of working); the 12207 profile, clause 6.3.7; mise run requirements:trace.
 * Gap: No measure of the requirements. Work: work/2026-12-06-29148-gap-measure-the-requirements.md (open)
 */
package Iso29148Clause663 {
    private import Traceability::*;
    private import Structure::*;

    requirement requirementsAreMeasured {
        doc /* The organization shall measure its requirements: the count of them by status, the frequency of their change, the count of them traced and verified, and the count of open items. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.6.3"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 6.6.3 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The series of metrics measures the way of working and not the requirements. The traced and verified counts are checks and not measures, and volatility and counts by status do not exist because status does not."; }
        subject organization : Organization;
    }

    verification def inspection_requirements_are_measured {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify requirementsAreMeasured; }
    }
}

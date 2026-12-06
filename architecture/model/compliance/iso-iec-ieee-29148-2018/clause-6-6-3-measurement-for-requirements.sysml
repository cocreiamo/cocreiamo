/* ISO/IEC/IEEE 29148:2018, clause 6.6.3, in the organization's words.
 *
 * Evidence: metrics/ (the series of the way of working); the 12207 profile, clause 6.3.7; mise run requirements:trace.
 * Gap: No measure of the requirements. Work: work/2026-12-06-29148-gap-measure-the-requirements.md (open)
 */
package Iso29148Clause663 {
    private import Traceability::*;
    private import Structure::*;

    requirement requirementsAreMeasured {
        doc /* The organization shall measure its requirements: how many there are by status, how often they change, how many are traced and verified, and how many open items remain. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.6.3"; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Tailored: the series of metrics measures the way of working and not the requirements. The traced and verified counts are checks and not measures, and volatility and counts by status do not exist because status does not."; }
        subject organization : Organization;
    }

    verification def validateRequirementsAreMeasured {
        subject organization : Organization;
        objective { verify requirementsAreMeasured; }
    }
}

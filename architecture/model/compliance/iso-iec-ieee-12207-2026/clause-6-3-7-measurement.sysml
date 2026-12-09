/* ISO/IEC/IEEE 12207:2026, clause 6.3.7, in the organization's words.
 *
 * Evidence: decisions lead-time-first, the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day; strategy/operating-model.md (measure to promote); requirement recurrences-are-counted-per-class; mise run metrics:report and the series metrics/series.csv (pull request 75 of the former `.github` repository, merged), measures on the ISO/IEC/IEEE 15939 model with the DORA names.
 * Gap: The measures are defined as requirements and generated from the records and the history, and the weekly series is appended; no threshold is set yet (the founder sets one after the first periods), and the series is empty until the first weekly run. Work: work/2026-12-03-operating-model-06-metrics-generated-from-end-of-task-records.md (done)
 */
package Iso12207Clause637 {
    private import Traceability::*;
    private import Structure::*;

    requirement measurementProcess {
        doc /* The organization shall define the measures it needs to manage its processes and products, collect them and use them. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.3.7"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.3.7 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Autonomy is promoted by numbers, so the measures are needed."; }
        subject organization : Organization;
    }

    verification def inspection_measurement_process {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify measurementProcess; }
    }
}

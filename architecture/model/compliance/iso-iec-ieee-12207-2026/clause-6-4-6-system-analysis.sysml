/* ISO/IEC/IEEE 12207:2026, clause 6.4.6, in the organization's words.
 *
 * Evidence: decisions the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day, lead-time-first, hosted-first-verification, no-own-or-larger-runners-for-now; the Analysis section of strategy/life-cycle-records.md.
 * Gap: The form (assumptions, result, need served) is written; the decision template of shared/ does not yet carry the section and no analysis uses it yet. Work: work/2026-12-03-analysis-assumptions-validation-criteria-and-activation.md (open)
 */
package Iso12207Clause646 {
    private import Traceability::*;
    private import Structure::*;

    requirement systemAnalysis {
        doc /* The organization shall analyse the system where a decision needs it: state the assumptions, do the analysis, and keep the result with its trace to the need. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.6"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.6 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The analyses are done inside decisions and not as a separate process; the outcomes are accepted as met by decision management."; }
        subject organization : Organization;
    }

    verification def inspection_system_analysis {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify systemAnalysis; }
    }
}

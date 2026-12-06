/* ISO/IEC/IEEE 12207:2026, clause 6.3.8, in the organization's words.
 *
 * Evidence: skills judging-a-lot, running-tests, responding-to-an-incident; requirements findings-carry-type-location-and-scenario, findings-posted-as-one-review, every-test-verifies-requirement, every-verification-names-requirement; decisions a-lot-is-a-pull-request-judged-by-a-fresh-reader, a-failed-scheduled-run-opens-an-issue; the incidents of the period read at the quarterly review.
 * Gap: Incidents and problems (d, e) are reviewed each quarter; no check yet requires that every incident has a postmortem or a learning (a test of shared/). Work: work/2026-12-03-process-and-risk-review-cycle.md (open)
 */
package Iso12207Clause638 {
    private import Traceability::*;
    private import Structure::*;

    requirement qualityAssurance {
        doc /* The organization shall plan and carry out quality assurance independent of the author, and handle the incidents and problems that it finds. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.3.8"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.3.8 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The author and the reviewer are different agents, and the judge assures quality."; }
        subject organization : Organization;
    }

    verification def inspection_quality_assurance {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify qualityAssurance; }
    }
}

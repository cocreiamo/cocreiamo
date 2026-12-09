/* ISO/IEC/IEEE 12207:2026, clause 6.3.1, in the organization's words.
 *
 * Evidence: work/ records; decisions lots-are-large-and-independent-by-files, the-pull-rule-limit-is-six, waves-and-batches, an-issue-is-intake-a-task-is-a-commitment; requirements work-records-well-formed, lot-templates-carry-required-fields, every-work-item-satisfies-requirement, work-claim-is-atomic-and-never-forces; the performance criteria and allocation sections of the epic file (portfolio/README.md).
 * Gap: Performance criteria (c) and resources committed (d) have a place in the epic file; no epic carries them yet. Work: work/2026-12-03-portfolio-allocation-and-planning-records.md (done)
 */
package Iso12207Clause631 {
    private import Traceability::*;
    private import Structure::*;

    requirement projectPlanning {
        doc /* The organization shall plan each project: its scope, its work, its performance criteria and the resources committed to it. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.3.1"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.3.1 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Work is planned as work items and lots."; }
        subject organization : Organization;
    }

    verification def inspection_project_planning {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify projectPlanning; }
    }
}

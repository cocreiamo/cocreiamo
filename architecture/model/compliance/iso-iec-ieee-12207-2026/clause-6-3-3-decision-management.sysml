/* ISO/IEC/IEEE 12207:2026, clause 6.3.3, in the organization's words.
 *
 * Evidence: decisions/ (many); skills recording-decisions, preparing-a-decision-request, one-way-doors, using-adrs; requirements decisions-well-formed, one-way-doors-need-decisions, rule-citations-resolve.
 * Gap: The decision form has context, decision, consequences and undo; it has no field for the alternatives evaluated (b). Work: work/2026-12-03-gaps-handed-to-other-repositories.md
 */
package Iso12207Clause633 {
    private import Traceability::*;
    private import Structure::*;

    requirement decisionManagement {
        doc /* The organization shall take its decisions in a defined way: identify the question, evaluate the alternatives, decide and record the decision with its reason. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.3.3"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.3.3 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Decisions are records with their rationale."; }
        subject organization : Organization;
    }

    verification def inspection_decision_management {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify decisionManagement; }
    }
}

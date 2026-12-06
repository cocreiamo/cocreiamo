/* ISO/IEC/IEEE 12207:2026, clause 6.2.3, in the organization's words.
 *
 * Evidence: portfolio/README.md; decisions cocreiamo-is-a-portfolio-of-vertical-businesses-on-one-platform, verticals-are-business-lines-each-an-organization; strategy/business-model.md; decisions charter-budget-raised, budgets-raised-under-autonomy; the epic file form in portfolio/README.md (performance criteria, allocation, closure).
 * Gap: The form of allocation (c), redirection and closure (f, g) is written as sections of the epic file; no vertical has yet received resources, so no epic carries an allocation line. Work: work/2026-12-03-portfolio-allocation-and-planning-records.md (done)
 */
package Iso12207Clause623 {
    private import Traceability::*;
    private import Structure::*;

    requirement portfolioManagement {
        doc /* The organization shall decide which projects and verticals it pursues, give each its resources, and redirect or end those that no longer serve it. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.2.3"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.2.3 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Choosing the verticals and their resources is the founder's decision."; }
        subject organization : Organization;
    }

    verification def inspection_portfolio_management {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify portfolioManagement; }
    }
}

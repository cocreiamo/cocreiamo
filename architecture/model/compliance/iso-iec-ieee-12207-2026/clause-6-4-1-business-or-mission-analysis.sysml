/* ISO/IEC/IEEE 12207:2026, clause 6.4.1, in the organization's words.
 *
 * Evidence: strategy/vision.md, business-model.md, gap-analysis.md, principles.md; decision the-vision-text-is-the-target-contradictions-are-resolved-one-by-one.
 * Gap: capabilities/ holds the first nine rows, each traced to the decision that establishes it (C28); the problem statements of strategy/gap-analysis.md are linked to the decisions that answer them (g). Work: work/2026-12-03-capability-map-and-target-models.md
 */
package Iso12207Clause641 {
    private import Traceability::*;
    private import Structure::*;

    requirement businessOrMissionAnalysis {
        doc /* The organization shall analyse its business or mission: define the problem or opportunity, the classes of solutions, and choose the one it pursues. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.1"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.1 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The vision, the business model and the gap analysis exist."; }
        subject organization : Organization;
    }

    verification def inspection_business_or_mission_analysis {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify businessOrMissionAnalysis; }
    }
}

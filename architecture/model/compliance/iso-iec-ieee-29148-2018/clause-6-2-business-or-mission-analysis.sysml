/* ISO/IEC/IEEE 29148:2018, clause 6.2, in the organization's words.
 *
 * Evidence: strategy/vision.md, business-model.md, gap-analysis.md; decisions/; runbooks/; the 12207 profile, clause 6.4.1.
 * Gap: The preliminary life cycle concepts are not written as concepts. Work: work/2026-12-06-29148-gap-operational-concepts-scenarios-and-states.md (open)
 */
package Iso29148Clause62 {
    private import Traceability::*;
    private import Structure::*;

    requirement businessOrMissionIsAnalysedBeforeRequirements {
        doc /* The organization shall define its business problem or opportunity, characterize the solution space, record the alternatives it considered and why one was chosen, and define the preliminary concepts of the life cycle. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 6.2 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The problem space, the alternatives and the choice are the vision, the business model, the gap analysis and the decision records. The preliminary concepts of the life cycle (operation, acquisition, deployment, support, retirement) are in pieces across the operating model, the runbooks and the decisions, and are not stated as concepts; no operational concept exists for the platform or for a tenant."; }
        subject organization : Organization;
    }

    verification def inspection_business_or_mission_is_analysed_before_requirements {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify businessOrMissionIsAnalysedBeforeRequirements; }
    }
}

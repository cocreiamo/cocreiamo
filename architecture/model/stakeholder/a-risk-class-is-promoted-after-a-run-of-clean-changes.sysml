package ARiskClassIsPromotedAfterARunOfCleanChanges {
    private import Traceability::*;
    private import Structure::*;

    requirement aRiskClassIsPromotedAfterARunOfCleanChanges {
        doc /* The organization shall promote a risk class after the number of changes of that class set by the threshold of this requirement, merged in a row with no revert and no defect missed by the judge, and demote it at the first incident. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "An agent acts alone only as far as measured results allow, so a class moves up on a clean run and down on the first incident."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;        subject organization : Organization;
        // Starting figures, approved by the founder on 2026-12-06 and to be measured; the first review that reads the measures of the way of working may change them.
        attribute minChangesInARowToPromote : ScalarValues::Integer = 20;
        attribute incidentsThatDemote : ScalarValues::Integer = 1;
    }

    verification def inspection_a_risk_class_is_promoted_after_a_run_of_clean_changes {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify aRiskClassIsPromotedAfterARunOfCleanChanges; }
    }
}

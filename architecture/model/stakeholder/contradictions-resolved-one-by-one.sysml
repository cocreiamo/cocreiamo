package ContradictionsResolvedOneByOne {
    private import Traceability::*;
    private import Structure::*;

    requirement contradictionsResolvedOneByOne {
        doc /* The organization shall resolve each contradiction between the vision text and the state of today with the founder, one at a time, and a decision record states which holds before either is taken as the target. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-vision-text-is-the-target-contradictions-are-resolved-one-by-one"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-the-vision-text-is-the-target-contradictions-are-resolved-one-by-one), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__contradictions_resolved_one_by_one {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify contradictionsResolvedOneByOne; }
    }
}

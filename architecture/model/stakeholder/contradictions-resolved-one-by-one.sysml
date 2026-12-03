package ContradictionsResolvedOneByOne {
    private import Traceability::*;
    private import Structure::*;

    requirement contradictionsResolvedOneByOne {
        doc /* Each contradiction between the vision text and the state of today shall
             * be resolved with the founder one at a time, and a decision record
             * shall say which holds, before either is taken as the target. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-vision-text-is-the-target-contradictions-are-resolved-one-by-one"; }
        subject organization : Organization;
    }

    verification def validate_contradictions_resolved_one_by_one {
        subject organization : Organization;
        objective { verify contradictionsResolvedOneByOne; }
    }
}

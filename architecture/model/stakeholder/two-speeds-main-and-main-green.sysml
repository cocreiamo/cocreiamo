package TwoSpeedsMainAndMainGreen {
    private import Traceability::*;
    private import Structure::*;

    requirement twoSpeedsMainAndMainGreen {
        doc /* Checks within the budget of the commit moment shall guard the way to the main line, with the full suite running once, at promotion to the verified line. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::quality; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability), and the model keeps that decision as a requirement that checks can read. The founder approved this wording on 2026-12-06 (decision 2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform)."; }
        subject organization : Organization;
    }

    verification def inspection_two_speeds_main_and_main_green {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify twoSpeedsMainAndMainGreen; }
    }
}

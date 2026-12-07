package TheFounderGetsSecurityTrainingEveryThreeMonths {
    private import Traceability::*;
    private import Structure::*;

    requirement theFounderGetsSecurityTrainingEveryThreeMonths {
        doc /* The copilot shall give the founder twenty minutes of security training in chat on new risks, once every three months. */
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder is the one person who builds and decides, so their training is short, in the place where they already read, and regular."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;        subject organization : Organization;
        // Starting figures, approved by the founder on 2026-12-06 and to be measured.
        attribute trainingMinutes : ScalarValues::Integer = 20;
        attribute maxMonthsBetweenTrainings : ScalarValues::Integer = 3;
    }

    verification def inspection_the_founder_gets_security_training_every_three_months {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify theFounderGetsSecurityTrainingEveryThreeMonths; }
    }
}

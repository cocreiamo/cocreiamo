package AppServesOneAudience {
    private import Anima::*;
    private import Traceability::*;

    requirement appServesOneAudience {
        doc /* An App shall serve exactly one audience. */
        frame TenantsStartFastOnAStandardInstance::tenantsStartFastOnAStandardInstance;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'functional'; rationale = "An App is what a user uses, built for one kind of user."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_app_serves_one_audience {
        subject sys : System;
        objective { verify appServesOneAudience; }
    }
}

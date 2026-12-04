package MissingAudienceRefusesEveryConfiguration {
    private import Status::*;
    private import Traceability::*;

    requirement missingAudienceRefusesEveryConfiguration {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* When the audience of the service is absent or empty, the service shall fail every configuration as not configured and accept none. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A service without its audience cannot tell whether a token was meant for it."; }
        subject monitor : Monitor;
    }

    satisfy missingAudienceRefusesEveryConfiguration by status.monitor;

    verification def test_a_service_without_its_audience_refuses_every_configuration {
        subject monitor : Monitor;
        objective { verify missingAudienceRefusesEveryConfiguration; }
    }
}

package TheModelAccessOfAnAgentJobExpiresInUnderAnHour {
    private import Shared::*;
    private import Traceability::*;
    private import ISQ::*;
    private import SI::*;

    requirement theModelAccessOfAnAgentJobExpiresInUnderAnHour {
        doc /* The access to the model service that an agent job holds shall
             * expire within the time held by this requirement and open nothing
             * but the model service. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An access that has expired by the end of the job leaves nothing to revoke if a value appears in a log."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
        // Founder's answer A6 of 2026-12-06: valid for less than an hour. Measured as the lifetime of the access issued to one job; no other evidence yet.
        attribute maxModelAccessSeconds : ISQ::DurationValue = 3600 [SI::s];
    }

    satisfy theModelAccessOfAnAgentJobExpiresInUnderAnHour by toolchain;

    verification def test_the_model_access_of_an_agent_job_expires_in_under_an_hour {
        subject tools : Toolchain;
        objective { verify theModelAccessOfAnAgentJobExpiresInUnderAnHour; }
    }
}

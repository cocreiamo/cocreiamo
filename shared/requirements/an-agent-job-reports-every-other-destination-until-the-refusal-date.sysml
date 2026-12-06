package AnAgentJobReportsEveryOtherDestinationUntilTheRefusalDate {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentJobReportsEveryOtherDestinationUntilTheRefusalDate {
        doc /* The job of an agent workflow shall report every attempt to reach
             * a destination outside its list and, from the refusal date that
             * the file of destinations holds before the first run, refuse it. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::quality; rationale = "A list learnt from a week of reports is complete, and a list guessed beforehand is not."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy anAgentJobReportsEveryOtherDestinationUntilTheRefusalDate by toolchain;

    verification def test_an_agent_job_reports_every_other_destination_until_the_refusal_date {
        subject tools : Toolchain;
        objective { verify anAgentJobReportsEveryOtherDestinationUntilTheRefusalDate; }
    }
}

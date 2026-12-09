package AnAgentJobHoldsOnlyItsModelAccessAndNoOtherRight {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentJobHoldsOnlyItsModelAccessAndNoOtherRight {
        doc /* The job of an agent workflow that runs a model shall hold no
             * credential other than its short-lived access to the model
             * service and a read-only credential of the repository, and no
             * right to obtain a credential for anything else. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An agent that holds a right beyond its access to the model service can use it when it is manipulated."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy anAgentJobHoldsOnlyItsModelAccessAndNoOtherRight by toolchain;

    verification def test_an_agent_job_holds_only_its_model_access_and_no_other_right {
        subject tools : Toolchain;
        objective { verify anAgentJobHoldsOnlyItsModelAccessAndNoOtherRight; }
    }
}

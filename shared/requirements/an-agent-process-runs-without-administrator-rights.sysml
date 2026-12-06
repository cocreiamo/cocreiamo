package AnAgentProcessRunsWithoutAdministratorRights {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentProcessRunsWithoutAdministratorRights {
        doc /* The process of an agent shall run on the runner without the
             * right to act as administrator. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An agent that can become administrator can read the memory and the files of every other step."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy anAgentProcessRunsWithoutAdministratorRights by toolchain;

    verification def test_an_agent_process_runs_without_administrator_rights {
        subject tools : Toolchain;
        objective { verify anAgentProcessRunsWithoutAdministratorRights; }
    }
}

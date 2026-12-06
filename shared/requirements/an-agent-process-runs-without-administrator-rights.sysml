package AnAgentProcessRunsWithoutAdministratorRights {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentProcessRunsWithoutAdministratorRights {
        doc /* The process of an agent shall run on the runner without the
             * right to act as administrator. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An agent that can become administrator can read the memory and the files of every other step."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy anAgentProcessRunsWithoutAdministratorRights by toolchain;

    verification def test_an_agent_process_runs_without_administrator_rights {
        subject tools : Toolchain;
        objective { verify anAgentProcessRunsWithoutAdministratorRights; }
    }
}

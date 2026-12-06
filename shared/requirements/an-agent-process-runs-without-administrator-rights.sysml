package AnAgentProcessRunsWithoutAdministratorRights {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentProcessRunsWithoutAdministratorRights {
        doc /* The process of an agent shall run on the runner without the
             * right to act as administrator. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An agent that can become administrator can read the memory and the files of every other step."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute toolNeedsAdministratorRightsToInstall : ScalarValues::Boolean;
        attribute installationIsAStepBeforeTheAgent : ScalarValues::Boolean;
        require constraint edgeToolNeedsAdministratorRightsToInstall { toolNeedsAdministratorRightsToInstall implies installationIsAStepBeforeTheAgent }
    }

    satisfy anAgentProcessRunsWithoutAdministratorRights by toolchain;

    verification def test_an_agent_process_runs_without_administrator_rights {
        subject tools : Toolchain;
        objective { verify anAgentProcessRunsWithoutAdministratorRights; }
    }
}

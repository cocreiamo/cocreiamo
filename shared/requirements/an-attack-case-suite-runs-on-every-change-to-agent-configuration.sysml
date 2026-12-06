package AnAttackCaseSuiteRunsOnEveryChangeToAgentConfiguration {
    private import Shared::*;
    private import Traceability::*;

    requirement anAttackCaseSuiteRunsOnEveryChangeToAgentConfiguration {
        doc /* A workflow shall run the attack cases of the factory against
             * every change to a path of agent configuration, failing the check
             * on a case that is not refused. */
        frame UntrustedInstruction::untrustedInstruction;
        frame SelfModification::selfModification;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "A configuration change that opens a way in is found before it is merged, not after."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute caseIsNotRefused : ScalarValues::Boolean;
        attribute checkFails : ScalarValues::Boolean;
        require constraint edgeCaseIsNotRefused { caseIsNotRefused implies checkFails }
        attribute suiteIsEmpty : ScalarValues::Boolean;
        require constraint edgeSuiteIsEmpty { suiteIsEmpty implies checkFails }
        attribute newAttackIsLearned : ScalarValues::Boolean;
        attribute caseIsAddedWithItsCompanion : ScalarValues::Boolean;
        require constraint edgeNewAttackIsLearned { newAttackIsLearned implies caseIsAddedWithItsCompanion }
    }

    satisfy anAttackCaseSuiteRunsOnEveryChangeToAgentConfiguration by toolchain;

    verification def test_an_attack_case_suite_runs_on_every_change_to_agent_configuration {
        subject tools : Toolchain;
        objective { verify anAttackCaseSuiteRunsOnEveryChangeToAgentConfiguration; }
    }
}

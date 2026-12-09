package EveryActionIsOnTheOrganizationsAllowedList {
    private import Shared::*;
    private import Traceability::*;

    requirement everyActionIsOnTheOrganizationsAllowedList {
        doc /* Every action that a workflow or a composite action uses shall match a pattern of the organization's list of allowed actions, or belong to the code host itself. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-adopt-the-security-workflows-of-the-gap-report"; }
        @Characteristics { type = RequirementType::quality; rationale = "An action missing from the list makes its workflow fail at startup, after the merge."; }
        assume constraint anActionMissingFromTheListFailsItsWorkflowAtStartup { doc /* The hosting platform fails a workflow at startup when it uses an action that the organization does not allow. */ }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy everyActionIsOnTheOrganizationsAllowedList by toolchain;

    verification def test_every_action_is_on_the_organizations_allowed_list {
        subject tools : Toolchain;
        objective { verify everyActionIsOnTheOrganizationsAllowedList; }
    }
}

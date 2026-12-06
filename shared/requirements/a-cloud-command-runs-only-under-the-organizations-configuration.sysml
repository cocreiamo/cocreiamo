package ACloudCommandRunsOnlyUnderTheOrganizationsConfiguration {
    private import Shared::*;
    private import Traceability::*;

    requirement aCloudCommandRunsOnlyUnderTheOrganizationsConfiguration {
        doc /* A command of the command line of the cloud provider shall run only under the configuration named for the organization. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A command run under another configuration acts on the wrong account and project."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy aCloudCommandRunsOnlyUnderTheOrganizationsConfiguration by toolchain;

    verification def test_a_cloud_command_runs_only_under_the_organizations_configuration {
        subject tools : Toolchain;
        objective { verify aCloudCommandRunsOnlyUnderTheOrganizationsConfiguration; }
    }
}

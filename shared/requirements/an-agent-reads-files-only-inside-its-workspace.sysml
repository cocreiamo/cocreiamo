package AnAgentReadsFilesOnlyInsideItsWorkspace {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentReadsFilesOnlyInsideItsWorkspace {
        doc /* The tool settings of an agent shall allow its file-reading tools
             * to read only inside the checkout of the run. */
        frame StolenCredential::stolenCredential;
        frame UntrustedInstruction::untrustedInstruction;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A file-reading tool that reaches the process information, the credential files or the home of the runner leaks the model key."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute pathLeavesTheCheckout : ScalarValues::Boolean;
        attribute readIsRefused : ScalarValues::Boolean;
        require constraint edgePathLeavesTheCheckout { pathLeavesTheCheckout implies readIsRefused }
        attribute pathIsALinkOutOfTheCheckout : ScalarValues::Boolean;
        require constraint edgePathIsALinkOutOfTheCheckout { pathIsALinkOutOfTheCheckout implies readIsRefused }
        attribute settingsAreMissing : ScalarValues::Boolean;
        attribute runDoesNotStart : ScalarValues::Boolean;
        require constraint edgeSettingsAreMissing { settingsAreMissing implies runDoesNotStart }
    }

    satisfy anAgentReadsFilesOnlyInsideItsWorkspace by toolchain;

    verification def test_an_agent_reads_files_only_inside_its_workspace {
        subject tools : Toolchain;
        objective { verify anAgentReadsFilesOnlyInsideItsWorkspace; }
    }
}

package AnAgentReadsFilesOnlyInsideItsWorkspace {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentReadsFilesOnlyInsideItsWorkspace {
        doc /* The tool settings of an agent shall allow its file-reading tools
             * to read only inside the checkout of the run. */
        frame StolenCredential::stolenCredential;
        frame UntrustedInstruction::untrustedInstruction;
        @FitnessFunction { trigger = Trigger::commit; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A file-reading tool that reaches the process information, the credential files or the home of the runner leaks the credential of the model service."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy anAgentReadsFilesOnlyInsideItsWorkspace by toolchain;

    verification def test_an_agent_reads_files_only_inside_its_workspace {
        subject tools : Toolchain;
        objective { verify anAgentReadsFilesOnlyInsideItsWorkspace; }
    }
}

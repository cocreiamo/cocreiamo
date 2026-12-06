package RepositoryTextIsEnglish {
    private import Shared::*;
    private import Traceability::*;

    requirement repositoryTextIsEnglish {
        doc /* The author shall write the text of every repository of the
             * organization in English; only a word of the founder quoted
             * verbatim in its own language is excepted. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-everything-written-is-english"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "One language lets every agent and reader work on every file."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy repositoryTextIsEnglish by toolchain;

    verification def test_repository_text_is_english {
        subject tools : Toolchain;
        objective { verify repositoryTextIsEnglish; }
    }
}

package LegalTextIsMergedOnlyAfterTheFounderReadsIt {
    private import Shared::*;
    private import Traceability::*;

    requirement legalTextIsMergedOnlyAfterTheFounderReadsIt {
        doc /* The founder shall read a text with legal or public effect, a
             * licence, a privacy notice, a trademark text or a security
             * policy, before it is merged, whatever its reversibility. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-legal-text-is-read-by-the-founder-before-merge"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Legal text has effects that a revert does not undo."; }
        subject tools : Toolchain;
    }

    satisfy legalTextIsMergedOnlyAfterTheFounderReadsIt by toolchain;

    verification def test_legal_text_is_merged_only_after_the_founder_reads_it {
        subject tools : Toolchain;
        objective { verify legalTextIsMergedOnlyAfterTheFounderReadsIt; }
    }
}

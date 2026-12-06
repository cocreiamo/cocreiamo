package NoTrackedTextReadsAsItalianOutsideQuotations {
    private import Shared::*;
    private import Traceability::*;

    requirement noTrackedTextReadsAsItalianOutsideQuotations {
        doc /* No tracked text file outside the declared pages of another language shall hold, outside quotations of the founder's words, the declared threshold of Italian function words or more. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-everything-written-is-english"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The part of repositoryTextIsEnglish a check can prove: a word list catches a page written in Italian, not a single sentence, which stays for the review."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy noTrackedTextReadsAsItalianOutsideQuotations by toolchain;

    verification def test_no_tracked_text_reads_as_italian_outside_quotations {
        subject tools : Toolchain;
        objective { verify noTrackedTextReadsAsItalianOutsideQuotations; }
    }
}

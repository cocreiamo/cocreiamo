package AQuotationOfTheFounderIsVerbatimInItsOriginalLanguageAndWhole {
    private import Shared::*;
    private import Traceability::*;

    requirement aQuotationOfTheFounderIsVerbatimInItsOriginalLanguageAndWhole {
        doc /* A record that quotes the founder shall hold the quotation verbatim, in its original language and whole, and a check that objects to the quotation is taught the quotation and never the quotation changed. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-nothing-left-to-memory"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A changed quotation puts words in the founder's mouth."; status = RequirementStatus::proposed; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy aQuotationOfTheFounderIsVerbatimInItsOriginalLanguageAndWhole by toolchain;

    verification def test_a_quotation_of_the_founder_is_verbatim_in_its_original_language_and_whole {
        subject tools : Toolchain;
        objective { verify aQuotationOfTheFounderIsVerbatimInItsOriginalLanguageAndWhole; }
    }
}

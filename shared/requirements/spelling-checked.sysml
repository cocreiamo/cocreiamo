package SpellingChecked {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R12'> spellingChecked {
        doc /* The text of the repository shall contain no known
             * misspelling. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-baseline-checks-of-every-repository"; }
        @Characteristics { type = RequirementType::quality; rationale = "Spelling errors hide terms from search and make text ambiguous."; priority = Priority::desirable; stability = Stability::stable; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy spellingChecked by toolchain;

    verification def test_R12_spelling_checked {
        subject tools : Toolchain;
        objective { verify spellingChecked; }
    }
}

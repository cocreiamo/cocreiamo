package CodeThatDiscardsDurableDataFailsClosed {
    private import Shared::*;
    private import Traceability::*;

    requirement codeThatDiscardsDurableDataFailsClosed {
        doc /* Code that discards durable data shall delete only what it proves it created and that nothing else touched, and stop and report when the proof is missing. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-code-that-discards-durable-data-fails-closed"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A question that could not be answered, treated as answered no, destroys what belonged to someone else."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy codeThatDiscardsDurableDataFailsClosed by toolchain;

    verification def test_code_that_discards_durable_data_fails_closed {
        subject tools : Toolchain;
        objective { verify codeThatDiscardsDurableDataFailsClosed; }
    }
}

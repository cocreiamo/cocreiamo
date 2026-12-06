package CodeLinted {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R13'> codeLinted {
        doc /* Every Python file and every shell script of the repository
             * shall pass linting, with every Python file in the canonical
             * format. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::quality; rationale = "Linted and formatted code gives the same result on every machine."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy codeLinted by toolchain;

    verification def test_R13_code_linted {
        subject tools : Toolchain;
        objective { verify codeLinted; }
    }
}

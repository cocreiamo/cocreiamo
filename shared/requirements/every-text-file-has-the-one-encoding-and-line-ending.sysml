package EveryTextFileHasTheOneEncodingAndLineEnding {
    private import Shared::*;
    private import Traceability::*;

    requirement everyTextFileHasTheOneEncodingAndLineEnding {
        doc /* Every text file of the monorepo shall be UTF-8 with line feeds,
             * a final newline and no trailing whitespace, except in Markdown. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::quality; rationale = "One encoding and line ending keeps the diffs and the checks the same on every machine."; }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy everyTextFileHasTheOneEncodingAndLineEnding by toolchain;

    verification def test_every_text_file_has_the_one_encoding_and_line_ending {
        subject tools : Toolchain;
        objective { verify everyTextFileHasTheOneEncodingAndLineEnding; }
    }
}

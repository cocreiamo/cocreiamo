package GeneratedFilesCurrent {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R6'> generatedFilesCurrent {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0020"; }
        doc /* Every file that can be derived from another file shall be
             * generated, and a check shall fail when a generated file is
             * out of date. */
        subject tools : Toolchain;
    }

    satisfy generatedFilesCurrent by toolchain;

    verification def test_generated_files_current {
        subject tools : Toolchain;
        objective { verify generatedFilesCurrent; }
    }
}

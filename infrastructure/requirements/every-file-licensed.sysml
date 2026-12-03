package EveryFileLicensed {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R3'> everyFileLicensed {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Source { kind = SourceKind::adr; adr = "0014"; }
        doc /* Every file in the repository shall carry copyright and
             * licence information. */
        subject tools : Toolchain;
    }

    satisfy everyFileLicensed by toolchain;

    verification def test_every_file_licensed {
        subject tools : Toolchain;
        objective { verify everyFileLicensed; }
    }
}

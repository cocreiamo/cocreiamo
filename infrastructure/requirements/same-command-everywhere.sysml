package SameCommandEverywhere {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R2'> sameCommandEverywhere {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0003"; }
        doc /* Every check shall be run by the same command on the
             * maintainer's machine and in the pipeline, with tools
             * installed only from the versions pinned in the
             * repository. */
        subject tools : Toolchain;
    }

    satisfy sameCommandEverywhere by toolchain;

    verification def test_R2_same_command_everywhere {
        subject tools : Toolchain;
        objective { verify sameCommandEverywhere; }
    }
}

package EveryDependencyPinned {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R1'> everyDependencyPinned {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0003"; }
        doc /* Every tool, provider, module and pipeline action shall be
             * referenced by a fixed version together with its checksum
             * or commit. Floating references such as "latest" shall not
             * be used. */
        subject tools : Toolchain;
    }

    satisfy everyDependencyPinned by toolchain;

    verification def test_every_dependency_pinned {
        subject tools : Toolchain;
        objective { verify everyDependencyPinned; }
    }
}

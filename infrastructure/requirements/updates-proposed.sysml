package UpdatesProposed {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R30'> updatesProposed {
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::adr; adr = "0010"; }
        doc /* A new version of any pinned tool, provider, module or
             * action shall be proposed as a pull request, and shall never
             * be applied without the maintainer's approval. */
        subject tools : Toolchain;
    }

    satisfy updatesProposed by toolchain;

    verification def test_R30_updates_proposed {
        subject tools : Toolchain;
        objective { verify updatesProposed; }
    }
}

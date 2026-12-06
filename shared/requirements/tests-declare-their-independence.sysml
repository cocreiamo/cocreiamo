package TestsDeclareTheirIndependence {
    private import Shared::*;
    private import Traceability::*;

    requirement testsDeclareTheirIndependence {
        doc /* A test of this repository shall share no file, port or
             * process with another test unless it declares the resource
             * it shares: a test that writes below the repository does so
             * in a directory named by a unique id, never in a fixed
             * name, so that the tests run together in any order and on
             * any worker. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-parallelism-audit-fixes-are-approved"; }
        @Characteristics { type = RequirementType::quality; rationale = "Tests can run side by side only if none depends on another or on a name they share."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy testsDeclareTheirIndependence by toolchain;

    verification def test_tests_declare_their_independence {
        subject tools : Toolchain;
        objective { verify testsDeclareTheirIndependence; }
    }
}

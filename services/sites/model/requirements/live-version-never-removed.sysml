package LiveVersionNeverRemoved {
    private import Sites::*;
    private import Traceability::*;

    requirement liveVersionNeverRemoved {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The version that is live shall never be removed, however
             * old it is. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject publisher : Publisher;
    }

    satisfy liveVersionNeverRemoved by sites.publisher;

    verification def test_live_version_never_removed {
        subject publisher : Publisher;
        objective { verify liveVersionNeverRemoved; }
    }
}

package OnlyLiveVersionReachable {
    private import Sites::*;
    private import Traceability::*;

    requirement onlyLiveVersionReachable {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* No request shall reach a file outside the version that is
             * live, whatever the path asks for. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject server : Server;
    }

    satisfy onlyLiveVersionReachable by sites.server;

    verification def test_only_live_version_reachable {
        subject server : Server;
        objective { verify onlyLiveVersionReachable; }
    }
}

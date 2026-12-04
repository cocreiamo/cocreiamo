package ThirdPartySnapshotsAreRefreshedFromUpstream {
    private import Shared::*;
    private import Traceability::*;

    requirement thirdPartySnapshotsAreRefreshedFromUpstream {
        doc /* Every snapshot of third-party code shall be compared with its upstream on a
             * schedule, and a newer upstream shall become a pull request that refreshes it. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "Forks do not fall silently behind their upstream."; }
        subject tools : Toolchain;
    }

    satisfy thirdPartySnapshotsAreRefreshedFromUpstream by toolchain;

    verification def test_third_party_snapshots_are_refreshed_from_upstream {
        subject tools : Toolchain;
        objective { verify thirdPartySnapshotsAreRefreshedFromUpstream; }
    }
}

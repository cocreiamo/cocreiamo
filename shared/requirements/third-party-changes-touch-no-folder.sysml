package ThirdPartyChangesTouchNoFolder {
    private import Shared::*;
    private import Traceability::*;

    requirement thirdPartyChangesTouchNoFolder {
        doc /* The change detection of the monorepo shall name no folder as touched when the changed paths lie under third_party, and every folder of third_party shall carry its METADATA.toml. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-our-checks-never-run-on-third-party-code"; }
        @Characteristics { type = RequirementType::functional; rationale = "Our checks must never run on the code of others, which we keep as upstream wrote it."; }
        subject tools : Toolchain;
    }

    satisfy thirdPartyChangesTouchNoFolder by toolchain;

    verification def test_third_party_changes_touch_no_folder {
        subject tools : Toolchain;
        objective { verify thirdPartyChangesTouchNoFolder; }
    }
}

package SharedAndRootConfigurationTouchEveryFolder {
    private import Shared::*;
    private import Traceability::*;

    requirement sharedAndRootConfigurationTouchEveryFolder {
        doc /* The change detection of the monorepo shall name every folder as touched when the change lies in shared, in the root configuration or in the workflows that run the checks, and when the change cannot be compared with a base. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo"; }
        @Characteristics { type = RequirementType::functional; rationale = "What every folder depends on cannot be proven safe by checking one folder."; }
        subject tools : Toolchain;
    }

    satisfy sharedAndRootConfigurationTouchEveryFolder by toolchain;

    verification def test_shared_and_root_configuration_touch_every_folder {
        subject tools : Toolchain;
        objective { verify sharedAndRootConfigurationTouchEveryFolder; }
    }
}

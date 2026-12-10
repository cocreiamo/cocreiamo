package EveryProviderInUseIsRegistered {
    private import Shared::*;
    private import Traceability::*;

    requirement everyProviderInUseIsRegistered {
        doc /* The register of providers shall hold, for every external service
             * the organization uses, what it is for, why it is admitted, the
             * limits that bind us, what we do when it fails and how we leave
             * it, and shall name every OpenTofu provider the code declares and
             * none that the code no longer declares. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-the-readiness-triage-is-approved-as-recommended-and-the-structure-comes-first"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "A provider reached through code without its limits, failure plan and exit is a dependency nobody can leave or survive the failure of."; }
        frame FounderCanLeaveEveryProvider::founderCanLeaveEveryProvider;
        subject tools : Toolchain;
    }

    satisfy everyProviderInUseIsRegistered by toolchain;

    verification def test_every_provider_in_use_is_registered {
        subject tools : Toolchain;
        objective { verify everyProviderInUseIsRegistered; }
    }

    verification def test_every_provider_in_use_is_registered_detects_violation {
        subject tools : Toolchain;
        objective { verify everyProviderInUseIsRegistered; }
    }
}

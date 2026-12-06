package ARunThatTheVendorRefusesIsNotAnAttempt {
    private import Shared::*;
    private import Traceability::*;

    requirement aRunThatTheVendorRefusesIsNotAnAttempt {
        doc /* The dispatcher shall not count as an attempt of its record a run
             * that the model service refused for quota or unavailability. */
        frame VendorOutage::vendorOutage;
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-agent-system-is-vendor-neutral"; }
        @Characteristics { type = RequirementType::functional; rationale = "A refusal of the vendor is not the fault of the record and must not stop it."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy aRunThatTheVendorRefusesIsNotAnAttempt by toolchain;

    verification def test_a_run_that_the_vendor_refuses_is_not_an_attempt {
        subject tools : Toolchain;
        objective { verify aRunThatTheVendorRefusesIsNotAnAttempt; }
    }
}

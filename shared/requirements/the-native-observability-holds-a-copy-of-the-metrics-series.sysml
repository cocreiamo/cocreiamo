package TheNativeObservabilityHoldsACopyOfTheMetricsSeries {
    private import Shared::*;
    private import Traceability::*;

    requirement theNativeObservabilityHoldsACopyOfTheMetricsSeries {
        doc /* The native observability of the product shall hold every line of the metrics series as a copy of the file in the repository, which stays the reference, and a difference between the two is a fault of the copy. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-observability-and-metering-are-capabilities-of-anima"; }
        @Characteristics { type = RequirementType::functional; rationale = "The product shows its own measures with the same series that the repository keeps."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy theNativeObservabilityHoldsACopyOfTheMetricsSeries by toolchain;

    verification def test_the_native_observability_holds_a_copy_of_the_metrics_series {
        subject tools : Toolchain;
        objective { verify theNativeObservabilityHoldsACopyOfTheMetricsSeries; }
    }
}

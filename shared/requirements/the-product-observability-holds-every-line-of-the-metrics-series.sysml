package TheProductObservabilityHoldsEveryLineOfTheMetricsSeries {
    private import Shared::*;
    private import Traceability::*;

    requirement theProductObservabilityHoldsEveryLineOfTheMetricsSeries {
        doc /* The native observability of the product shall hold every line of the metrics series. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-observability-and-metering-are-capabilities-of-anima"; }
        @Characteristics { type = RequirementType::functional; rationale = "The product shows its own measures with the same series that the organization keeps."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : ProductObservability;
    }

    satisfy theProductObservabilityHoldsEveryLineOfTheMetricsSeries by observability;

    verification def test_the_product_observability_holds_every_line_of_the_metrics_series {
        subject tools : ProductObservability;
        objective { verify theProductObservabilityHoldsEveryLineOfTheMetricsSeries; }
    }
}

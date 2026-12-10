package TheProductObservabilityHoldsEveryLineOfTheMetricsSeries {
    private import Shared::*;
    private import Traceability::*;

    requirement theProductObservabilityHoldsEveryLineOfTheMetricsSeries {
        doc /* The native observability of the product shall show every line of the metrics series by reading the recorded series, which is its one source of truth, and shall keep no copy of it. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-content-ledger-and-logs-are-three-flows-apart"; }
        @Characteristics { type = RequirementType::functional; rationale = "One fact kept twice is two sources of truth; the product reads the series the organization keeps."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : ProductObservability;
    }

    satisfy theProductObservabilityHoldsEveryLineOfTheMetricsSeries by observability;

    verification def test_the_product_observability_holds_every_line_of_the_metrics_series {
        subject tools : ProductObservability;
        objective { verify theProductObservabilityHoldsEveryLineOfTheMetricsSeries; }
    }
}

package DriftReportedInOnePullRequest {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement driftReportedInOnePullRequest {
        doc /* A lasting drift shall update the one open pull request and open
             * no second. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "One open report per drift keeps the maintainer from reading the same difference twice."; }
        subject repo : Repository;
    }

    satisfy driftReportedInOnePullRequest by infrastructure.repository;

    verification def test_drift_reported_in_one_pull_request {
        subject repo : Repository;
        objective { verify driftReportedInOnePullRequest; }
    }
}

package MetricsSeriesHoldsOneLinePerWeekPerMeasure {
    private import Shared::*;
    private import Traceability::*;

    requirement metricsSeriesHoldsOneLinePerWeekPerMeasure {
        doc /* The weekly task shall append the measures to a time series kept in git, one line per week
             * per measure with the week, the measure, the value, the threshold (empty until one is
             * set) and the version of the definition, written for the last complete week and never
             * again for a week and a measure that the file already holds. A weekly workflow that
             * opens a pull request writes it, and a repository opts in by calling it. A file of
             * the security measures of the week (the open vulnerabilities of each severity, the median
             * days to patch, the libyear) that the caller gives gets the same lines; the weekly task
             * leaves the value of a measure that the file lacks empty and never zero, and refuses a
             * value that is not a non-negative number.
             * Information need: how does each measure move over time.
             * Indicator: the series itself; decision criterion: those of the measures it holds.
             * Derived measure: the value of the week; function: the measure over the week.
             * Base measure: week; method: the ISO week of a day; scale: ordinal. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::functional; rationale = "A series in git shows how each measure moves over time."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 15939:2017"; clause = "A.2"; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy metricsSeriesHoldsOneLinePerWeekPerMeasure by toolchain;

    verification def test_metrics_series_holds_one_line_per_week_per_measure {
        subject tools : Toolchain;
        objective { verify metricsSeriesHoldsOneLinePerWeekPerMeasure; }
    }

    verification def test_metrics_series_holds_one_line_per_week_per_measure_security_measures {
        subject tools : Toolchain;
        objective { verify metricsSeriesHoldsOneLinePerWeekPerMeasure; }
    }

}

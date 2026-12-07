package EachReportOfTheFirstWeekBecomesAListLineOrADesignFix {
    private import Shared::*;
    private import Traceability::*;

    requirement eachReportOfTheFirstWeekBecomesAListLineOrADesignFix {
        doc /* At the end of the first week of reports, each reported
             * destination shall become a line of the list with its reason or a
             * record of a design fix. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "A report that nobody turns into a decision teaches nothing and leaves the list wrong."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy eachReportOfTheFirstWeekBecomesAListLineOrADesignFix by toolchain;

    verification def test_each_report_of_the_first_week_becomes_a_list_line_or_a_design_fix {
        subject tools : Toolchain;
        objective { verify eachReportOfTheFirstWeekBecomesAListLineOrADesignFix; }
    }
}

package TheFastRuleChecksRunBeforeAPushAndInCi {
    private import Shared::*;
    private import Traceability::*;

    requirement theFastRuleChecksRunBeforeAPushAndInCi {
        doc /* The toolchain shall run, in the pre-push hook and in CI,
             * the checks of the language of the requirements, of the
             * names, of the work records and of the generated files, so
             * that a rule is met on the machine before a push costs a run
             * of the queue. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-flow-without-hotspots"; }
        @Characteristics { type = RequirementType::quality; rationale = "Lanes met the language of the requirements, the length of names and stale registers only in CI, one push and one queue run per mistake."; }
        subject tools : Toolchain;
    }

    satisfy theFastRuleChecksRunBeforeAPushAndInCi by toolchain;

    verification def test_the_fast_rule_checks_run_before_a_push_and_in_ci {
        subject tools : Toolchain;
        objective { verify theFastRuleChecksRunBeforeAPushAndInCi; }
    }
}

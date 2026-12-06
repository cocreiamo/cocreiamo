package CoreWithinBudget {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R15'> coreWithinBudget {
        doc /* The context that every session loads, the core of the
             * agent standards and the instructions file of the
             * repository, shall raise an alert, a warning and never a
             * failure, when it exceeds a size threshold held by this
             * requirement: the alert is a signal that something is
             * wrong, and the threshold is not raised to silence it.
             * Founder, 2026-12-03: «meglio skill grandi che non hanno
             * budget token, token system prompt solo un alert o
             * comunque un segnale che c'è qualcosa che non va». A skill,
             * a reference, a charter, a role and an environment profile
             * have no size budget at all. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-core-of-the-standards"; }
        @Characteristics { type = RequirementType::quality; rationale = "What every session loads costs every session, so growth must raise an alert."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
        attribute maxCoreBytes : ScalarValues::Integer = 1536;
        attribute maxAgentsBytes : ScalarValues::Integer = 6000;
    }

    satisfy coreWithinBudget by toolchain;

    verification def test_R15_core_within_budget {
        subject tools : Toolchain;
        objective { verify coreWithinBudget; }
    }
}

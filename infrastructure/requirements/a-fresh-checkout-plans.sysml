package AFreshCheckoutPlans {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aFreshCheckoutPlans {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        doc /* Every program the pipeline starts shall find the folders its
             * environment names and that a tool refuses to start without,
             * so that a checkout with no cache plans as one with a warm cache.
             * The commands that start a program outside the pipeline's
             * context, and the mise tasks that call a tool directly, are the
             * reviewer's to route through it. */
        subject repo : Repository;
    }

    satisfy aFreshCheckoutPlans by infrastructure.repository;

    verification def test_a_fresh_checkout_plans {
        subject repo : Repository;
        objective { verify aFreshCheckoutPlans; }
    }

    verification def test_a_fresh_checkout_plans_detects_violation {
        subject repo : Repository;
        objective { verify aFreshCheckoutPlans; }
    }
}

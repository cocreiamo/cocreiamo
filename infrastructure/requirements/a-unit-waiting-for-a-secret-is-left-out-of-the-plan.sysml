package AUnitWaitingForASecretIsLeftOutOfThePlan {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aUnitWaitingForASecretIsLeftOutOfThePlan {
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-cloudflare-dashboard-sign-in-goes-through-the-workspace"; }
        doc /* The plan task shall leave out, with a warning that names the unit
             * and the secret, every unit that reads a secret of Secret Manager
             * whose versions list no enabled one, and shall not fail for it. */
        subject repo : Repository;
    }

    satisfy aUnitWaitingForASecretIsLeftOutOfThePlan by infrastructure.repository;

    verification def test_a_unit_waiting_for_a_secret_is_left_out_of_the_plan {
        subject repo : Repository;
        objective { verify aUnitWaitingForASecretIsLeftOutOfThePlan; }
    }
}

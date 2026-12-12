package TheWayBackIntoTheDashboardExistsAndIsDeclared {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theWayBackIntoTheDashboardExistsAndIsDeclared {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-cloudflare-dashboard-sign-in-goes-through-the-workspace"; }
        doc /* While the dashboard of the edge platform accepts only the
             * Workspace, a token that turns the single sign-on off shall
             * exist, shall be declared in this repository by its name,
             * its one permission and its account, with no end date and no
             * address filter, and shall be adopted, never made again, by
             * the code; its value shall be kept offline and never enter a
             * repository, a state, a chat or a session. */
        subject sys : System;
    }

    satisfy theWayBackIntoTheDashboardExistsAndIsDeclared by infrastructure;

    verification def test_the_way_back_into_the_dashboard_exists_and_is_declared {
        subject sys : System;
        objective { verify theWayBackIntoTheDashboardExistsAndIsDeclared; }
    }
}

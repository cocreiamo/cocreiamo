package SiteBudgetsRunByThePinnedTool {
    private import Sites::*;
    private import Traceability::*;

    requirement siteBudgetsRunByThePinnedTool {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The budgets of a site shall be judged over the folder of the
             * built site by one pinned version of the tool, in one run unless
             * a whole number of runs of one or more is asked; any other
             * number of runs shall be refused, and warming the cache shall
             * only fetch that same version. */
        @Source { kind = SourceKind::decision; decision = "2026-11-30-a-site-repository-holds-no-model-of-its-own"; }
        subject publisher : Publisher;
    }

    satisfy siteBudgetsRunByThePinnedTool by sites.publisher;

    verification def test_site_budgets_run_by_the_pinned_tool {
        subject publisher : Publisher;
        objective { verify siteBudgetsRunByThePinnedTool; }
    }
}

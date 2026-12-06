package DeploymentFrequencyIsMergesToTheMainLinePerWeek {
    private import Shared::*;
    private import Traceability::*;

    requirement deploymentFrequencyIsMergesToTheMainLinePerWeek {
        doc /* The deployment frequency (the DORA measure of that name) shall be the number of
             * deployments per week, a deployment being a commit on the first-parent line of the
             * main branch.
             * Information need: how often is a change delivered.
             * Indicator: deployments per week over the period; decision criterion: a fall over
             * two consecutive periods opens a work item to find its cause.
             * Derived measure: deployments per week; function: the number of deployments of the
             * period divided by its weeks, at least one week.
             * Base measure: deployment; method: list the first-parent commits of the history;
             * scale: ratio, a count of commits dated by their author time. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::functional; rationale = "How often a change is delivered is a measure of the way of working."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 15939:2017"; clause = "A.2"; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        // Unverified: the decision criteria name no number; the founder sets one after the
        // first periods of data.
    }

    satisfy deploymentFrequencyIsMergesToTheMainLinePerWeek by toolchain;

    verification def test_deployment_frequency_is_merges_to_the_main_line_per_week {
        subject tools : Toolchain;
        objective { verify deploymentFrequencyIsMergesToTheMainLinePerWeek; }
    }
}

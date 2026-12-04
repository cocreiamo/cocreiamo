package ThePipelineApprovesOnlyWhenEverythingHolds {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement thePipelineApprovesOnlyWhenEverythingHolds {
        doc /* The approval gate shall approve a change only when the switch is
             * on, the verdict holds and no reason to refuse remains. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        subject repo : Repository;
    }

    satisfy thePipelineApprovesOnlyWhenEverythingHolds by infrastructure.repository;

    verification def test_the_pipeline_approves_only_when_everything_holds {
        subject repo : Repository;
        objective { verify thePipelineApprovesOnlyWhenEverythingHolds; }
    }

    verification def test_every_script_a_pipeline_task_calls_beside_it_exists {
        subject repo : Repository;
        objective { verify thePipelineApprovesOnlyWhenEverythingHolds; }
    }
}

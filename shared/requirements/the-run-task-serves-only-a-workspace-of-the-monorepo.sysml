package TheRunTaskServesOnlyAWorkspaceOfTheMonorepo {
    private import Shared::*;
    private import Traceability::*;

    requirement theRunTaskServesOnlyAWorkspaceOfTheMonorepo {
        doc /* The run task shall serve only a workspace of the monorepo. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A run task that serves any folder lets a typed path start the wrong site."; }
        subject tools : Toolchain;
    }

    satisfy theRunTaskServesOnlyAWorkspaceOfTheMonorepo by toolchain;

    verification def test_the_run_task_serves_only_a_workspace_of_the_monorepo {
        subject tools : Toolchain;
        objective { verify theRunTaskServesOnlyAWorkspaceOfTheMonorepo; }
    }
}

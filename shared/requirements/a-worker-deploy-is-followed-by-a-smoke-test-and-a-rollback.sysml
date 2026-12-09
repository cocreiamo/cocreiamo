package AWorkerDeployIsFollowedByASmokeTestAndARollback {
    private import Shared::*;
    private import Traceability::*;

    requirement aWorkerDeployIsFollowedByASmokeTestAndARollback {
        doc /* The workflow that deploys a Worker shall run, as the step after the deploy, a smoke test that holds no secret and checks what the Worker is for, and the rollback to the version before when that smoke test fails. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-one-deploy-step-after-publish-kargo-and-flagger-are-rejected"; }
        @Characteristics { type = RequirementType::functional; rationale = "A deploy that no one looks at after it is the last place a broken Worker is found, by the person who uses it."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy aWorkerDeployIsFollowedByASmokeTestAndARollback by toolchain;

    verification def test_the_smoke_test_is_the_step_after_the_deploy_and_the_rollback_follows_its_failure {
        subject tools : Toolchain;
        objective { verify aWorkerDeployIsFollowedByASmokeTestAndARollback; }
    }

    verification def test_the_smoke_test_holds_no_secret {
        subject tools : Toolchain;
        objective { verify aWorkerDeployIsFollowedByASmokeTestAndARollback; }
    }

    verification def test_the_smoke_test_of_sites_passes_on_a_page_and_fails_on_an_error {
        subject tools : Toolchain;
        objective { verify aWorkerDeployIsFollowedByASmokeTestAndARollback; }
    }

    verification def test_the_smoke_test_of_status_checks_the_data_of_the_page {
        subject tools : Toolchain;
        objective { verify aWorkerDeployIsFollowedByASmokeTestAndARollback; }
    }

    verification def test_the_smoke_test_of_build_cache_needs_both_refusals {
        subject tools : Toolchain;
        objective { verify aWorkerDeployIsFollowedByASmokeTestAndARollback; }
    }
}

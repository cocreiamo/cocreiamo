package APullRequestNeverWritesTheBuildCache {
    private import Shared::*;
    private import Traceability::*;

    requirement aPullRequestNeverWritesTheBuildCache {
        doc /* A hosted build shall upload to the remote cache only when it runs
             * for a push to the default branch; a pull request, a queued change,
             * a start by hand and every other run shall read the cache and upload
             * nothing. The check reads the configuration of the build tool and
             * the choice a run makes; the refusal of a write that does not come
             * from the default branch is the cache service's own, verified there. */
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "What a branch uploads, every later build reuses: a branch that is not yet reviewed must not decide it."; priority = Priority::essential; stability = Stability::stable; }
        subject tools : Toolchain;
    }

    satisfy aPullRequestNeverWritesTheBuildCache by toolchain;

    verification def test_a_pull_request_never_writes_the_build_cache {
        subject tools : Toolchain;
        objective { verify aPullRequestNeverWritesTheBuildCache; }
    }
}

package EveryCacheKeyAWorkflowAsksForIsNotEmpty {
    private import Shared::*;
    private import Traceability::*;

    requirement everyCacheKeyAWorkflowAsksForIsNotEmpty {
        doc /* Every cache key that a workflow asks for shall be the non-empty
             * value of a line of a file of the repository. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::quality; rationale = "An empty key makes every run share one cache entry."; }
        assume constraint anEmptyCacheKeySharesOneEntry { doc /* The hosting platform stores every run that asks for an empty cache key under one entry. */ }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy everyCacheKeyAWorkflowAsksForIsNotEmpty by toolchain;

    verification def test_every_cache_key_a_workflow_asks_for_is_not_empty {
        subject tools : Toolchain;
        objective { verify everyCacheKeyAWorkflowAsksForIsNotEmpty; }
    }

    verification def test_every_cache_key_a_workflow_asks_for_is_not_empty_key_is_the_named_line {
        subject tools : Toolchain;
        objective { verify everyCacheKeyAWorkflowAsksForIsNotEmpty; }
    }

    verification def test_every_cache_key_a_workflow_asks_for_is_not_empty_empty_when_line_missing {
        subject tools : Toolchain;
        objective { verify everyCacheKeyAWorkflowAsksForIsNotEmpty; }
    }
}

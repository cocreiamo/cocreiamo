package APullRequestRunStaysWithinItsApiBudget {
    private import Shared::*;
    private import Traceability::*;

    requirement aPullRequestRunStaysWithinItsApiBudget {
        doc /* The workflows a pull request starts shall hold no more steps that
             * ask the REST API of GitHub with the job's token than the budget
             * declared in .github/pipeline, counted over the generated
             * workflows with every path filter matching and every static
             * matrix at its size, a token handed behind an input counted for the
             * callers that set it; each of them cancels its run in progress when a
             * new push arrives. The title of a pull request is
             * read from the event, not from the API. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-ci-downloads-are-cached-by-design"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Every run of the repository draws on one hourly allowance of the job token, so a push that burns it turns the checks of every other pull request red without a defect."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy aPullRequestRunStaysWithinItsApiBudget by toolchain;

    verification def test_a_pull_request_run_stays_within_its_api_budget {
        subject tools : Toolchain;
        objective { verify aPullRequestRunStaysWithinItsApiBudget; }
    }
}

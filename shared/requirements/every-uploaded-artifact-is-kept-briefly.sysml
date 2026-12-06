package EveryUploadedArtifactIsKeptBriefly {
    private import Shared::*;
    private import Traceability::*;

    requirement everyUploadedArtifactIsKeptBriefly {
        doc /* Every artifact that a workflow uploads shall declare a retention
             * that does not exceed the limit held by this requirement. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An artifact kept by default stays for months, and a saved plan holds data that expires."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        assume constraint anArtifactIsKeptForMonthsByDefault { doc /* The hosting platform keeps an uploaded artifact for months when the workflow states no retention. */ }
        subject tools : Toolchain;
        // A count of days, as the artifact action takes it; holds on the hosted runners of the
        // workflows. Evidence: the longest retention declared on 2026-12-04 is 7 days (plans and
        // summaries of the pipeline), the site artifact and a drift summary keep 1 day.
        attribute maxRetentionDays : ScalarValues::Integer = 7;
    }

    satisfy everyUploadedArtifactIsKeptBriefly by toolchain;

    verification def test_every_uploaded_artifact_is_kept_briefly {
        subject tools : Toolchain;
        objective { verify everyUploadedArtifactIsKeptBriefly; }
    }
}

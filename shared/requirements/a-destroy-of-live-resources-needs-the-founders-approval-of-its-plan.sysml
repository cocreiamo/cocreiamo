package ADestroyOfLiveResourcesNeedsTheFoundersApprovalOfItsPlan {
    private import Shared::*;
    private import Traceability::*;

    requirement aDestroyOfLiveResourcesNeedsTheFoundersApprovalOfItsPlan {
        doc /* A destroy of live resources through the pipeline shall start only on the founder's approval of that plan, and never under a standing authorisation. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-destroy-approved-in-session"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A destroy cannot be undone, so no earlier general approval may cover it."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy aDestroyOfLiveResourcesNeedsTheFoundersApprovalOfItsPlan by toolchain;

    verification def test_a_destroy_of_live_resources_needs_the_founders_approval_of_its_plan {
        subject tools : Toolchain;
        objective { verify aDestroyOfLiveResourcesNeedsTheFoundersApprovalOfItsPlan; }
    }
}

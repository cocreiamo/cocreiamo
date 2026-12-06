package EveryVerificationNamesRequirement {
    private import Shared::*;
    private import Traceability::*;

    requirement everyVerificationNamesRequirement {
        doc /* Every verification of the model shall verify a requirement of
         * the model. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-conformance-lives-in-compliance-profiles"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A verification of nothing proves nothing."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy everyVerificationNamesRequirement by toolchain;

    verification def test_every_verification_names_requirement {
        subject tools : Toolchain;
        objective { verify everyVerificationNamesRequirement; }
    }
}

package ANameSaysItsRoleAndNeverTheProduct {
    private import Shared::*;
    private import Traceability::*;

    requirement aNameSaysItsRoleAndNeverTheProduct {
        doc /* A name shall say the role of the thing and never the product or
             * tool behind it, including the name of a requirement and of its
             * file. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-core-line-on-names"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A name that names a product has to change when the product does."; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-agent-system-is-vendor-neutral"; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        frame FounderCanLeaveEveryProvider::founderCanLeaveEveryProvider;
        subject tools : Toolchain;
    }

    satisfy aNameSaysItsRoleAndNeverTheProduct by toolchain;

    verification def test_a_name_says_its_role_and_never_the_product {
        subject tools : Toolchain;
        objective { verify aNameSaysItsRoleAndNeverTheProduct; }
    }
}

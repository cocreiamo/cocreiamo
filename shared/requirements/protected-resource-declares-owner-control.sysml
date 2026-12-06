package ProtectedResourceDeclaresOwnerControl {
    private import Shared::*;
    private import Traceability::*;

    // Approved by the founder on 2026-12-03. The
    // verifications are pending: tests/pending.toml.
    requirement protectedResourceDeclaresOwnerControl {
        doc /* Every protected resource shall declare its owner and at least
             * one control that is enforced in the repository of that owner,
             * and a control in the repository of a requester never counts
             * as the protection. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-security-control-lives-with-the-owner-of-the-resource"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A control in the requester's repository can be changed by the requester."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject owners : ResourceOwner;
    }

    satisfy protectedResourceDeclaresOwnerControl by owners;

    verification def test_every_protected_resource_declares_owner_control {
        subject tools : Toolchain;
        objective { verify protectedResourceDeclaresOwnerControl; }
    }
}

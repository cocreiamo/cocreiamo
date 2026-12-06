package AssistantIdentityHoldsNoAdministratorPower {
    private import Shared::*;
    private import Traceability::*;

    requirement assistantIdentityHoldsNoAdministratorPower {
        doc /* The identity with which an assistant acting for a person
             * touches the organization shall hold no administrator power,
             * to review, approve, merge, administer or apply; the host of
             * the assistant holds no credential that carries it, and the
             * owner of the resource checks the permissions of that
             * identity. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-security-control-lives-with-the-owner-of-the-resource"; }
        @Characteristics { type = RequirementType::quality; rationale = "An assistant acting for a person must not be able to approve or apply its own work."; }
        frame AssistantHoldsNoAdministratorPower::assistantHoldsNoAdministratorPower;
        subject owners : ResourceOwner;
    }

    satisfy assistantIdentityHoldsNoAdministratorPower by owners;

    verification def test_assistant_identity_holds_no_administrator_power {
        subject tools : Toolchain;
        objective { verify assistantIdentityHoldsNoAdministratorPower; }
    }
}

package NamingRegisterWellFormed {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R28'> namingRegisterWellFormed {
        doc /* The register of names shall declare every class once, sorted,
             * with its discovery, grammar, pattern, owner and a bound on
             * length, and with an example that its pattern accepts and a
             * counter-example that it refuses. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-naming-is-standardised-by-class-formulas"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "The naming check reads the register, so its entries must be complete."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy namingRegisterWellFormed by toolchain;

    verification def test_R28_naming_register_well_formed {
        subject tools : Toolchain;
        objective { verify namingRegisterWellFormed; }
    }
}

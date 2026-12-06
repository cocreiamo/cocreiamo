package CoreLinesNameEnforcer {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R16'> coreLinesNameEnforcer {
        doc /* Every line of the core shall fit within the line limit held
             * by this requirement, naming the moment or the check that
             * enforces it, from the known ones. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-core-of-the-standards"; }
        @Characteristics { type = RequirementType::quality; rationale = "A line of the core that no check enforces is only a wish."; priority = Priority::desirable; stability = Stability::stable; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
        attribute maxCoreLineBytes : ScalarValues::Integer = 160;
    }

    satisfy coreLinesNameEnforcer by toolchain;

    verification def test_R16_core_lines_name_enforcer {
        subject tools : Toolchain;
        objective { verify coreLinesNameEnforcer; }
    }
}

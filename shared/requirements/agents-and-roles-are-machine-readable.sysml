package AgentsAndRolesAreMachineReadable {
    private import Shared::*;
    private import Traceability::*;

    requirement agentsAndRolesAreMachineReadable {
        doc /* Every team charter and every role shall declare in its front
             * matter a class of model, the capabilities of its tools from a
             * closed set, and the skills it names, all of which exist, with
             * no capability to edit held by a role that judges. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-composition-of-agents"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "Generators and checks read charters and roles, so their fields must be exact."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        frame FounderCanLeaveEveryProvider::founderCanLeaveEveryProvider;
        subject tools : Toolchain;
    }

    satisfy agentsAndRolesAreMachineReadable by toolchain;

    verification def test_agents_and_roles_are_machine_readable {
        subject tools : Toolchain;
        objective { verify agentsAndRolesAreMachineReadable; }
    }
}

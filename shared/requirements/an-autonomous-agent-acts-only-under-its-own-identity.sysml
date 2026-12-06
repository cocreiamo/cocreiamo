package AnAutonomousAgentActsOnlyUnderItsOwnIdentity {
    private import Shared::*;
    private import Traceability::*;

    requirement anAutonomousAgentActsOnlyUnderItsOwnIdentity {
        doc /* An autonomous agent shall act only under its own identity and never under the identity of a developer. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Mixed identities make the actor of a change unknown and the limits of each meaningless."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy anAutonomousAgentActsOnlyUnderItsOwnIdentity by toolchain;

    verification def test_an_autonomous_agent_acts_only_under_its_own_identity {
        subject tools : Toolchain;
        objective { verify anAutonomousAgentActsOnlyUnderItsOwnIdentity; }
    }
}

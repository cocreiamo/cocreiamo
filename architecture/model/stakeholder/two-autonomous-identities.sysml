package TwoAutonomousIdentities {
    private import Traceability::*;
    private import Structure::*;

    requirement twoAutonomousIdentities {
        doc /* The autonomous side shall have two identities, author and reviewer, plus the founder's assistant, with its coordination a deterministic workflow, never an agent. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-simplification-of-the-agent-system"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-simplification-of-the-agent-system), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__two_autonomous_identities {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify twoAutonomousIdentities; }
    }
}

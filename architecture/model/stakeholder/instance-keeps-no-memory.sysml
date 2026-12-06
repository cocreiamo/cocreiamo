package InstanceKeepsNoMemory {
    private import Traceability::*;
    private import Structure::*;

    requirement instanceKeepsNoMemory {
        doc /* An agent instance shall keep no memory outside the records in git, and at the end of a task a record states the goal, the outcome, the time, the rework, the review findings, the denials, the surprises and what would have avoided the error. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__instance_keeps_no_memory {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify instanceKeepsNoMemory; }
    }
}

package OneInterfaceToTheFounder {
    private import Traceability::*;
    private import Structure::*;

    requirement oneInterfaceToTheFounder {
        doc /* The founder shall talk to one session, with the work inside a repository done by subagents started in that repository's folder, each with its brief written to a file. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-parent-session-is-the-single-interface"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-the-parent-session-is-the-single-interface), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__one_interface_to_the_founder {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify oneInterfaceToTheFounder; }
    }
}

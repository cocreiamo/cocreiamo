package HostedFirstVerification {
    private import Traceability::*;
    private import Structure::*;

    requirement hostedFirstVerification {
        doc /* The organization shall verify an agent's change hosted first: before a push the workstation runs only the secret scan, the commit signature and the formatting, and the checks of the commit moment run hosted on every push of a work branch. */
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder decided it on 2026-11-28 (decision 2026-11-28-hosted-first-verification), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__hosted_first_verification {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify hostedFirstVerification; }
    }
}

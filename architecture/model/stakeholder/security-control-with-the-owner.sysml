package SecurityControlWithTheOwner {
    private import Traceability::*;
    private import Structure::*;

    requirement securityControlWithTheOwner {
        doc /* A security control shall be enforced by the owner of the protected resource and not by its requester, with an inventory of the protected resources and a periodic attack test, made with requester credentials, that the control refuses. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-security-control-lives-with-the-owner-of-the-resource"; }
        @Characteristics { type = RequirementType::quality; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-a-security-control-lives-with-the-owner-of-the-resource), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__security_control_with_the_owner {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify securityControlWithTheOwner; }
    }
}

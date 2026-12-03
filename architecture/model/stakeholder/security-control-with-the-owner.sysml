package SecurityControlWithTheOwner {
    private import Traceability::*;
    private import Structure::*;

    requirement securityControlWithTheOwner {
        doc /* A security control shall be enforced by the owner of the protected
             * resource and not by its requester, with an
             * inventory of the protected resources and a periodic
             * attack test, made with requester credentials, that
             * shall be refused. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-security-control-lives-with-the-owner-of-the-resource"; }
        subject organization : Organization;
    }

    verification def validate_security_control_with_the_owner {
        subject organization : Organization;
        objective { verify securityControlWithTheOwner; }
    }
}

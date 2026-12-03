package HostedFirstVerification {
    private import Traceability::*;
    private import Structure::*;

    requirement hostedFirstVerification {
        doc /* Verification of an agent's change shall run hosted first: before a
             * push the workstation shall run only the secret
             * scan, the commit signature and the formatting, and
             * the checks of the commit moment shall run hosted on
             * every push of a work branch. */
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        subject organization : Organization;
    }

    verification def validate_hosted_first_verification {
        subject organization : Organization;
        objective { verify hostedFirstVerification; }
    }
}

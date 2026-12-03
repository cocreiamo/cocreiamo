package CredentialsRotate {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R37'> credentialsRotate {
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::adr; adr = "0020"; }
        doc /* Every stored credential shall declare how often it is
             * replaced, or why it never is, and a credential older than
             * its declared interval shall be reported to the
             * maintainer. */
        subject pipe : Pipeline;
    }

    satisfy credentialsRotate by infrastructure.pipeline;

    verification def test_R37_credentials_rotate {
        subject sys : System;
        objective { verify credentialsRotate; }
    }
}

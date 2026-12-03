package ExpiredCredentialFailsClearly {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R33'> expiredCredentialFailsClearly {
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::adr; adr = "0005"; }
        doc /* When a stored credential of a managed platform is no
             * longer valid, the pipeline shall fail before planning and
             * shall say which credential is not valid, without showing
             * it. */
        subject pipe : Pipeline;
    }

    satisfy expiredCredentialFailsClearly by infrastructure.pipeline;

    verification def test_R33_expired_credential_fails_clearly {
        subject sys : System;
        objective { verify expiredCredentialFailsClearly; }
    }
}

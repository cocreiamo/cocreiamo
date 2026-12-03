package PullRequestCannotDecryptWriteSecrets {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R16.1'> pullRequestCannotDecryptWriteSecrets {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0005"; }
        @Source { kind = SourceKind::adr; adr = "0006"; }
        doc /* A job run for a pull request shall be refused when it
             * asks the key service to decrypt the secrets that can
             * change resources. */
        subject federation : IdentityFederation;
    }

    satisfy pullRequestCannotDecryptWriteSecrets by infrastructure.identityFederation;

    verification def test_R16_1_pull_request_cannot_decrypt_write_secrets {
        subject sys : System;
        objective { verify pullRequestCannotDecryptWriteSecrets; }
    }
}

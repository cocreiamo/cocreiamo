package ReadAndWriteCredentialsSeparated {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R16'> readAndWriteCredentialsSeparated {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0005"; }
        @Source { kind = SourceKind::adr; adr = "0006"; }
        doc /* Credentials that can change resources shall be decryptable
             * only by the identity that applies from the main branch.
             * The identity used for a pull request shall be able to read
             * resources and state, and nothing more. Its negative cases are
             * the requirements R16.1 and R16.2. */
        subject federation : IdentityFederation;
    }

    satisfy readAndWriteCredentialsSeparated by infrastructure.identityFederation;

    verification def test_read_and_write_credentials_separated {
        subject sys : System;
        objective { verify readAndWriteCredentialsSeparated; }
    }
}

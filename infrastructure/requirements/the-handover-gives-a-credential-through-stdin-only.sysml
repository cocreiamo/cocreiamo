package TheHandoverGivesACredentialThroughStdinOnly {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theHandoverGivesACredentialThroughStdinOnly {
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        doc /* The handover task shall give a credential to its environment
             * through standard input only, and refuse a line that is not a
             * handover, a credential with no file and a credential that was
             * not decrypted. */
        subject repo : Repository;
    }

    satisfy theHandoverGivesACredentialThroughStdinOnly by infrastructure.repository;

    verification def test_the_handover_gives_a_credential_through_stdin_only {
        subject repo : Repository;
        objective { verify theHandoverGivesACredentialThroughStdinOnly; }
    }

    verification def test_the_handover_gives_a_credential_through_stdin_only_another_name {
        subject repo : Repository;
        objective { verify theHandoverGivesACredentialThroughStdinOnly; }
    }

    verification def test_the_handover_gives_a_credential_through_stdin_only_line {
        subject repo : Repository;
        objective { verify theHandoverGivesACredentialThroughStdinOnly; }
    }

    verification def test_the_handover_gives_a_credential_through_stdin_only_no_file {
        subject repo : Repository;
        objective { verify theHandoverGivesACredentialThroughStdinOnly; }
    }

    verification def test_the_handover_gives_a_credential_through_stdin_only_not_decrypted {
        subject repo : Repository;
        objective { verify theHandoverGivesACredentialThroughStdinOnly; }
    }

    verification def test_the_handover_gives_a_credential_through_stdin_only_empty_list {
        subject repo : Repository;
        objective { verify theHandoverGivesACredentialThroughStdinOnly; }
    }

    verification def test_the_handover_gives_a_credential_through_stdin_only_failure {
        subject repo : Repository;
        objective { verify theHandoverGivesACredentialThroughStdinOnly; }
    }

    verification def test_the_handover_gives_a_credential_through_stdin_only_signed_claim {
        subject repo : Repository;
        objective { verify theHandoverGivesACredentialThroughStdinOnly; }
    }
}

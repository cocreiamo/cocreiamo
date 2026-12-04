package ARunLogIsEncryptedAndNeverPrinted {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aRunLogIsEncryptedAndNeverPrinted {
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        doc /* The pipeline shall encrypt the log of a run, keep it in clear
             * nowhere when the encryption fails, and print no credential. */
        subject repo : Repository;
    }

    satisfy aRunLogIsEncryptedAndNeverPrinted by infrastructure.repository;

    verification def test_a_run_log_is_encrypted_and_never_printed {
        subject repo : Repository;
        objective { verify aRunLogIsEncryptedAndNeverPrinted; }
    }

    verification def test_a_run_log_is_encrypted_and_never_printed_unencryptable {
        subject repo : Repository;
        objective { verify aRunLogIsEncryptedAndNeverPrinted; }
    }

    verification def test_a_run_log_is_encrypted_and_never_printed_credentials {
        subject repo : Repository;
        objective { verify aRunLogIsEncryptedAndNeverPrinted; }
    }
}

package ASecretIsWrittenOnlyIntoItsOwnFile {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aSecretIsWrittenOnlyIntoItsOwnFile {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        doc /* The secret task shall write a secret into its own file with the
             * value on no command line, and leave the old file whole when the
             * encryption fails. */
        subject repo : Repository;
    }

    satisfy aSecretIsWrittenOnlyIntoItsOwnFile by infrastructure.repository;

    verification def test_a_secret_is_written_only_into_its_own_file {
        subject repo : Repository;
        objective { verify aSecretIsWrittenOnlyIntoItsOwnFile; }
    }

    verification def test_a_secret_is_written_only_into_its_own_file_apply_credential {
        subject repo : Repository;
        objective { verify aSecretIsWrittenOnlyIntoItsOwnFile; }
    }

    verification def test_a_secret_is_written_only_into_its_own_file_name {
        subject repo : Repository;
        objective { verify aSecretIsWrittenOnlyIntoItsOwnFile; }
    }

    verification def test_a_secret_is_written_only_into_its_own_file_empty_value {
        subject repo : Repository;
        objective { verify aSecretIsWrittenOnlyIntoItsOwnFile; }
    }

    verification def test_a_secret_is_written_only_into_its_own_file_failed_encryption {
        subject repo : Repository;
        objective { verify aSecretIsWrittenOnlyIntoItsOwnFile; }
    }
}

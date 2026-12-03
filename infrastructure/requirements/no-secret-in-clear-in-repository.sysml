package NoSecretInClearInRepository {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R13'> noSecretInClearInRepository {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0005"; }
        doc /* Every secret kept in the repository shall be encrypted
             * with a key of the key service. No secret shall appear in
             * clear in any file or in the history. */
        subject repo : Repository;
    }

    satisfy noSecretInClearInRepository by infrastructure.repository;

    verification def test_no_secret_in_clear_in_repository {
        subject sys : System;
        objective { verify noSecretInClearInRepository; }
    }
}

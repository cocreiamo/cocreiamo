package NoClientNameInClear {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R34'> noClientNameInClear {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0011"; }
        doc /* A client shall be named in the repository only by a
             * generated codename. Its real name, its domain and the
             * identifiers of its resources shall appear only encrypted,
             * and no data about a person shall be kept in the repository
             * at all. */
        subject repo : Repository;
    }

    satisfy noClientNameInClear by infrastructure.repository;

    verification def test_no_client_name_in_clear {
        subject sys : System;
        objective { verify noClientNameInClear; }
    }
}

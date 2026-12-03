package NothingByHandUndeclared {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R35'> nothingByHandUndeclared {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0012"; }
        doc /* Everything configured by hand on a managed platform shall
             * be declared in one register in the repository, with the
             * reason why it is not described as code. */
        subject repo : Repository;
    }

    satisfy nothingByHandUndeclared by infrastructure.repository;

    verification def test_R35_nothing_by_hand_undeclared {
        subject sys : System;
        objective { verify nothingByHandUndeclared; }
    }
}

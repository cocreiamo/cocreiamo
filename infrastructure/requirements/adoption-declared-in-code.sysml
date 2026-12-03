package AdoptionDeclaredInCode {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R23'> adoptionDeclaredInCode {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0009"; }
        doc /* Every existing resource shall be adopted by a declaration
             * in the repository that is reviewed and applied like any
             * other change, not by a command run by hand against the
             * state. */
        subject repo : Repository;
    }

    satisfy adoptionDeclaredInCode by infrastructure.repository;

    verification def test_R23_adoption_declared_in_code {
        subject sys : System;
        objective { verify adoptionDeclaredInCode; }
    }
}

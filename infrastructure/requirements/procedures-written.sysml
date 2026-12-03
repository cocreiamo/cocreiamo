package ProceduresWritten {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R32'> proceduresWritten {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0004"; }
        @Source { kind = SourceKind::adr; adr = "0005"; }
        @Source { kind = SourceKind::adr; adr = "0009"; }
        @Source { kind = SourceKind::adr; adr = "0010"; }
        doc /* The repository shall hold a written procedure for the
             * bootstrap, for adding or replacing a secret, for restoring
             * a state and for answering a leaked credential. */
        subject repo : Repository;
    }

    satisfy proceduresWritten by infrastructure.repository;

    verification def test_procedures_written {
        subject sys : System;
        objective { verify proceduresWritten; }
    }
}

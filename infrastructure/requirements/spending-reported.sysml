package SpendingReported {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R9'> spendingReported {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0009"; }
        doc /* The maintainer and a second contact shall be notified when
             * the spending of the platform that hosts the state store
             * and the key service passes a declared threshold. */
        subject sys : System;
    }

    satisfy spendingReported by infrastructure;

    verification def test_R9_spending_reported {
        subject sys : System;
        objective { verify spendingReported; }
    }
}

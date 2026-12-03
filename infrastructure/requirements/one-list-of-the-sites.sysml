package OneListOfTheSites {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R47'> oneListOfTheSites {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0020"; }
        doc /* The sites shall be listed once; every service that needs
             * the list shall read it from where the pipeline writes it,
             * and no service shall keep a list of its own. */
        subject sys : System;
    }

    satisfy oneListOfTheSites by infrastructure;

    verification def test_R47_one_list_of_the_sites {
        subject sys : System;
        objective { verify oneListOfTheSites; }
    }
}

package EveryChangePlanned {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R25'> everyChangePlanned {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0007"; }
        doc /* Every pull request from a branch of the repository shall
             * receive a plan of the units it affects and a public
             * summary of that plan. */
        subject pipe : Pipeline;
    }

    satisfy everyChangePlanned by infrastructure.pipeline;

    verification def test_every_change_planned {
        subject sys : System;
        objective { verify everyChangePlanned; }
    }
}

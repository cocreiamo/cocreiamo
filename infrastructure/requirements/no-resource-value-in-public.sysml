package NoResourceValueInPublic {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R19'> noResourceValueInPublic {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0008"; }
        doc /* The public outputs of the pipeline (comments, logs, job
             * summaries, issues) shall show at most the addresses of the
             * resources and the action planned for each. They shall
             * never show the value of an attribute of a resource. */
        subject pipe : Pipeline;
    }

    satisfy noResourceValueInPublic by infrastructure.pipeline;

    verification def test_no_resource_value_in_public {
        subject sys : System;
        objective { verify noResourceValueInPublic; }
    }
}

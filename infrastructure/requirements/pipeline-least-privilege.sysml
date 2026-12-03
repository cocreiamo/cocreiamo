package PipelineLeastPrivilege {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R21'> pipelineLeastPrivilege {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0006"; }
        doc /* Every job of the pipeline shall declare the least
             * permissions it needs, shall pin every action it uses by
             * commit, and shall pass no untrusted input to a shell. */
        subject pipe : Pipeline;
    }

    satisfy pipelineLeastPrivilege by infrastructure.pipeline;

    verification def test_R21_pipeline_least_privilege {
        subject sys : System;
        objective { verify pipelineLeastPrivilege; }
    }
}

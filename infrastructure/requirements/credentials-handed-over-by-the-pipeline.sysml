package CredentialsHandedOverByThePipeline {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R41'> credentialsHandedOverByThePipeline {
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::adr; adr = "0016"; }
        doc /* A credential that a workflow of another repository needs
             * shall reach it from the pipeline when it applies, into
             * the environment a declaration names and nowhere else, or
             * into the repository alone where a tool writes its
             * workflows; no person shall hold its value on the way. */
        subject pipe : Pipeline;
    }

    satisfy credentialsHandedOverByThePipeline by infrastructure.pipeline;

    verification def test_credentials_handed_over_by_the_pipeline {
        subject sys : System;
        objective { verify credentialsHandedOverByThePipeline; }
    }
}

package PullRequestCannotWriteState {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R16.2'> pullRequestCannotWriteState {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0005"; }
        @Source { kind = SourceKind::adr; adr = "0006"; }
        doc /* A job run for a pull request shall be refused when it
             * writes to the state store. */
        subject federation : IdentityFederation;
    }

    satisfy pullRequestCannotWriteState by infrastructure.identityFederation;

    verification def test_R16_2_pull_request_cannot_write_state {
        subject sys : System;
        objective { verify pullRequestCannotWriteState; }
    }
}

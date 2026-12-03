package OutsideChangeGetsNoCredential {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R18'> outsideChangeGetsNoCredential {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0006"; }
        doc /* A pull request from outside the repository shall obtain no
             * credential, no secret and no federated token, and a
             * comment shall never start a job that holds one. */
        subject pipe : Pipeline;
    }

    satisfy outsideChangeGetsNoCredential by infrastructure.pipeline;

    verification def test_R18_outside_change_gets_no_credential {
        subject sys : System;
        objective { verify outsideChangeGetsNoCredential; }
    }
}

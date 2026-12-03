package TokenIssuedForThisService {
    private import Status::*;
    private import Traceability::*;

    requirement tokenIssuedForThisService {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A token shall be accepted only when the hosting platform is its
             * issuer and this service is the audience it was asked for. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy tokenIssuedForThisService by status.monitor;

    verification def test_token_issued_for_this_service {
        subject monitor : Monitor;
        objective { verify tokenIssuedForThisService; }
    }
}

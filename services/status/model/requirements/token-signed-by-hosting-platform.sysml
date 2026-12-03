package TokenSignedByHostingPlatform {
    private import Status::*;
    private import Traceability::*;

    requirement tokenSignedByHostingPlatform {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A configuration shall be accepted only with a token of a job that
             * the hosting platform signed with the one algorithm it uses; with
             * no token, or a token signed by anyone else, with a shared secret
             * or not at all, it shall be refused as unauthenticated and nothing
             * stored. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy tokenSignedByHostingPlatform by status.monitor;

    verification def test_token_signed_by_hosting_platform {
        subject monitor : Monitor;
        objective { verify tokenSignedByHostingPlatform; }
    }
}

package EveryRequestWithoutAnAccessTokenIsRefused {
    private import Backstage::*;
    private import Traceability::*;

    requirement everyRequestWithoutAnAccessTokenIsRefused {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The portal shall refuse with 403 every request that carries no Cloudflare Access token, before the container is woken. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A request that skipped Access must never wake the container or reach the portal."; }
        subject portal : Portal;
    }

    satisfy everyRequestWithoutAnAccessTokenIsRefused by backstage.portal;

    verification def test_every_request_without_an_access_token_is_refused {
        subject portal : Portal;
        objective { verify everyRequestWithoutAnAccessTokenIsRefused; }
    }

    verification def test_every_request_without_an_access_token_is_refused_detects_violation {
        subject portal : Portal;
        objective { verify everyRequestWithoutAnAccessTokenIsRefused; }
    }
}

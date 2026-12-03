package EveryResponseCarriesSecurityHeaders {
    private import Sites::*;
    private import Traceability::*;

    requirement everyResponseCarriesSecurityHeaders {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Every response of a site shall carry the security headers
             * common to all sites, whatever its status. */
        @Source { kind = SourceKind::decision; decision = "2026-11-30-a-site-repository-holds-no-model-of-its-own"; }
        subject site : Site;
    }

    satisfy everyResponseCarriesSecurityHeaders by site;

    verification def test_every_response_carries_security_headers {
        subject server : Server;
        objective { verify everyResponseCarriesSecurityHeaders; }
    }
}

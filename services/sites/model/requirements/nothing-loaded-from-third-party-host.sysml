package NothingLoadedFromThirdPartyHost {
    private import Sites::*;
    private import Traceability::*;

    requirement nothingLoadedFromThirdPartyHost {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A page of a site shall load nothing from a host that is
             * not the site's own. */
        @Source { kind = SourceKind::decision; decision = "2026-11-30-a-site-repository-holds-no-model-of-its-own"; }
        subject site : Site;
    }

    satisfy nothingLoadedFromThirdPartyHost by site;

    verification def test_nothing_loaded_from_third_party_host {
        subject site : Site;
        objective { verify nothingLoadedFromThirdPartyHost; }
    }
}

package SiteDeclaresContentSecurityPolicy {
    private import Sites::*;
    private import Traceability::*;

    requirement siteDeclaresContentSecurityPolicy {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A site shall declare the content security policy its
             * responses carry. */
        @Source { kind = SourceKind::decision; decision = "2026-11-30-a-site-repository-holds-no-model-of-its-own"; }
        subject site : Site;
    }

    satisfy siteDeclaresContentSecurityPolicy by site;

    verification def test_site_declares_content_security_policy {
        subject site : Site;
        objective { verify siteDeclaresContentSecurityPolicy; }
    }
}

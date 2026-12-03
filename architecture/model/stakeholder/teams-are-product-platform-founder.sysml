package TeamsAreProductPlatformFounder {
    private import Traceability::*;
    private import Structure::*;

    requirement teamsAreProductPlatformFounder {
        doc /* The organization shall have three teams, product, platform and
             * founder, with the shared repository and the
             * infrastructure owned by the platform and the
             * architecture repository owned by the founder, who
             * shall be able to manage it with the copilot. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-teams-are-product-platform-founder"; }
        subject organization : Organization;
    }

    verification def validate_teams_are_product_platform_founder {
        subject organization : Organization;
        objective { verify teamsAreProductPlatformFounder; }
    }
}

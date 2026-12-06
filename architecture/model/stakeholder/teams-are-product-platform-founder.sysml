package TeamsAreProductPlatformFounder {
    private import Traceability::*;
    private import Structure::*;

    requirement teamsAreProductPlatformFounder {
        doc /* The organization shall have three teams, product, platform and founder, with the platform owning the shared repository and the infrastructure, and the founder owning the architecture repository and able to manage it with the copilot. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-teams-are-product-platform-founder"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-teams-are-product-platform-founder), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection_teams_are_product_platform_founder {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify teamsAreProductPlatformFounder; }
    }
}

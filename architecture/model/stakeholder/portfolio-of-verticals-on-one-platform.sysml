package PortfolioOfVerticalsOnOnePlatform {
    private import Traceability::*;
    private import Structure::*;

    requirement portfolioOfVerticalsOnOnePlatform {
        doc /* The company shall be a portfolio of vertical businesses served by one horizontal technology platform, and an autonomous company at steady state. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-cocreiamo-is-a-portfolio-of-vertical-businesses-on-one-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-cocreiamo-is-a-portfolio-of-vertical-businesses-on-one-platform), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__portfolio_of_verticals_on_one_platform {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify portfolioOfVerticalsOnOnePlatform; }
    }
}

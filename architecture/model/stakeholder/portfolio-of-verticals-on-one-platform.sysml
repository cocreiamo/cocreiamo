package PortfolioOfVerticalsOnOnePlatform {
    private import Traceability::*;
    private import Structure::*;

    requirement portfolioOfVerticalsOnOnePlatform {
        doc /* The company shall be a portfolio of vertical businesses served by one horizontal
             * technology platform, and shall be an autonomous company at steady
             * state. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-cocreiamo-is-a-portfolio-of-vertical-businesses-on-one-platform"; }
        subject organization : Organization;
    }

    verification def validate_portfolio_of_verticals_on_one_platform {
        subject organization : Organization;
        objective { verify portfolioOfVerticalsOnOnePlatform; }
    }
}

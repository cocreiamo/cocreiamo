package VerticalIsATenant {
    private import Traceability::*;
    private import Structure::*;

    requirement verticalIsATenant {
        doc /* Each vertical shall be a business line of the company, not a separate
             * company, and shall be one tenant of the platform. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-verticals-are-business-lines-each-an-organization"; }
        subject organization : Organization;
    }

    verification def validate_vertical_is_a_tenant {
        subject organization : Organization;
        objective { verify verticalIsATenant; }
    }
}

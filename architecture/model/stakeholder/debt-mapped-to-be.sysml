package DebtMappedToBe {
    private import Traceability::*;
    private import Structure::*;

    requirement debtMappedToBe {
        doc /* The debt of each repository shall be mapped as-is against the to-
             * be, kept as a compliance review, and aligned. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-debt-of-each-repository-is-mapped-against-the-to-be"; }
        subject organization : Organization;
    }

    verification def validate_debt_mapped_to_be {
        subject organization : Organization;
        objective { verify debtMappedToBe; }
    }
}

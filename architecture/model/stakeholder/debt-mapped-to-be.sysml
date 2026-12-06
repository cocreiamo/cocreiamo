package DebtMappedToBe {
    private import Traceability::*;
    private import Structure::*;

    requirement debtMappedToBe {
        doc /* The organization shall map the debt of each repository as-is against the to-be, keep the map as a compliance review and align the debt to the to-be. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-debt-of-each-repository-is-mapped-against-the-to-be"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-the-debt-of-each-repository-is-mapped-against-the-to-be), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__debt_mapped_to_be {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify debtMappedToBe; }
    }
}

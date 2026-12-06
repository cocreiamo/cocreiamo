package BrandNamesMayBeWritten {
    private import Traceability::*;
    private import Structure::*;

    requirement brandNamesMayBeWritten {
        doc /* The repositories shall permit brand names and exclude the real names of tenants and the names of persons. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-brand-names-may-be-written-rogita-is-the-first"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-brand-names-may-be-written-rogita-is-the-first), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__brand_names_may_be_written {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify brandNamesMayBeWritten; }
    }
}

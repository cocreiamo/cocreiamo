package AssumptionsFitOnePerson {
    private import Traceability::*;
    private import Structure::*;

    requirement assumptionsFitOnePerson {
        doc /* Every assumption of cost, legal form and effort shall fit one person
             * working alone as a freelancer. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-founder-works-alone-as-a-freelancer"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-the-founder-works-alone-as-a-freelancer), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__assumptions_fit_one_person {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify assumptionsFitOnePerson; }
    }
}

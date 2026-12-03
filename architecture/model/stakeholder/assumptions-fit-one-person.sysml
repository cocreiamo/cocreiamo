package AssumptionsFitOnePerson {
    private import Traceability::*;
    private import Structure::*;

    requirement assumptionsFitOnePerson {
        doc /* Every assumption of cost, legal form and effort shall fit one person
             * working alone as a freelancer. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-founder-works-alone-as-a-freelancer"; }
        subject organization : Organization;
    }

    verification def validate_assumptions_fit_one_person {
        subject organization : Organization;
        objective { verify assumptionsFitOnePerson; }
    }
}

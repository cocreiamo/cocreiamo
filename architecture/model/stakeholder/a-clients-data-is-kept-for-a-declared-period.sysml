package AClientsDataIsKeptForADeclaredPeriod {
    private import Traceability::*;
    private import Structure::*;

    requirement aClientsDataIsKeptForADeclaredPeriod {
        doc /* The organization shall keep the data of a client after the end of the relationship only
             * for a period that is declared to the client, and never longer. */
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-04 (decision 2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__a_clients_data_is_kept_for_a_declared_period {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify aClientsDataIsKeptForADeclaredPeriod; }
    }
}

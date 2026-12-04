package AClientsDataIsKeptForADeclaredPeriod {
    private import Traceability::*;
    private import Structure::*;

    requirement aClientsDataIsKeptForADeclaredPeriod {
        doc /* The organization shall keep the data of a client after the end of the relationship only
             * for a period that is declared to the client, and never longer. */
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps"; }
        subject organization : Organization;
    }

    verification def validate_a_clients_data_is_kept_for_a_declared_period {
        subject organization : Organization;
        objective { verify aClientsDataIsKeptForADeclaredPeriod; }
    }
}

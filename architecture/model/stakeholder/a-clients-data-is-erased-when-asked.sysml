package AClientsDataIsErasedWhenAsked {
    private import Traceability::*;
    private import Structure::*;

    requirement aClientsDataIsErasedWhenAsked {
        doc /* The organization shall erase the data of a client on request, or when the declared
             * period of retention ends, at the host and in its own backups, and record what was
             * erased and when. */
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps"; }
        subject organization : Organization;
    }

    verification def validate_a_clients_data_is_erased_when_asked {
        subject organization : Organization;
        objective { verify aClientsDataIsErasedWhenAsked; }
    }
}

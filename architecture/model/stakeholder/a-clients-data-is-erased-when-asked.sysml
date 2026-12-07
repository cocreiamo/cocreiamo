package AClientsDataIsErasedWhenAsked {
    private import Traceability::*;
    private import Structure::*;

    requirement aClientsDataIsErasedWhenAsked {
        doc /* The organization shall erase the data of a client on request, or when the declared period of retention ends, at the host and in its own backups. */
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder decided it on 2026-12-04 (decision 2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection_a_clients_data_is_erased_when_asked {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify aClientsDataIsErasedWhenAsked; }
    }
}

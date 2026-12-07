package AClientsDataCanLeaveAtTheEnd {
    private import Traceability::*;
    private import Structure::*;

    requirement aClientsDataCanLeaveAtTheEnd {
        doc /* At the end of the relationship with a client, the organization shall hand the client the whole of their data, the files, the database and the media of their site, in a form the client can use elsewhere. */
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder decided it on 2026-12-04 (decision 2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection_a_clients_data_can_leave_at_the_end {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify aClientsDataCanLeaveAtTheEnd; }
    }
}

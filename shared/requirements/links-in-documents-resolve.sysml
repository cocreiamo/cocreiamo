package LinksInDocumentsResolve {
    private import Shared::*;
    private import Traceability::*;

    requirement linksInDocumentsResolve {
        doc /* Every link in the documents of the monorepo shall resolve, checked before the
             * merge and on a schedule. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "Documents do not point readers to nothing."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy linksInDocumentsResolve by toolchain;

    verification def test_links_in_documents_resolve {
        subject tools : Toolchain;
        objective { verify linksInDocumentsResolve; }
    }
}

package OneBacklogFormat {
    private import Traceability::*;
    private import Structure::*;

    requirement oneBacklogFormat {
        doc /* Every repository shall keep its backlog in one format, the work
             * record under work/, and its skills shall have no
             * duplicate. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-simplification-of-the-agent-system"; }
        subject organization : Organization;
    }

    verification def validate_one_backlog_format {
        subject organization : Organization;
        objective { verify oneBacklogFormat; }
    }
}

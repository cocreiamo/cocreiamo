package ArchitectureSplitByUse {
    private import Traceability::*;
    private import Structure::*;

    requirement architectureSplitByUse {
        doc /* A file shall stay in the shared repository only if an agent
             * working in another repository must read it, and
             * what is read to decide and to remember shall be in
             * the public architecture repository, which shall
             * hold no secret, no real tenant name and no personal
             * name. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-architecture-is-split-by-use"; }
        subject organization : Organization;
    }

    verification def validate_architecture_split_by_use {
        subject organization : Organization;
        objective { verify architectureSplitByUse; }
    }
}

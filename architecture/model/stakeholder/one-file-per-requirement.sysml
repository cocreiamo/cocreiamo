package OneFilePerRequirement {
    private import Traceability::*;
    private import Structure::*;

    requirement oneFilePerRequirement {
        doc /* Every requirement shall be one file, in every repository, and the
             * stakeholder requirements shall be kept in the
             * architecture repository. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-one-file-per-requirement"; }
        subject organization : Organization;
    }

    verification def validate_one_file_per_requirement {
        subject organization : Organization;
        objective { verify oneFilePerRequirement; }
    }
}

package AutoMergeIsOn {
    private import Traceability::*;
    private import Structure::*;

    requirement autoMergeIsOn {
        doc /* A pull request that passes the required checks and the judge shall
             * merge by itself through auto-merge, so that
             * governance runs without the founder reviewing every
             * change. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-auto-merge-is-on"; }
        subject organization : Organization;
    }

    verification def validate_auto_merge_is_on {
        subject organization : Organization;
        objective { verify autoMergeIsOn; }
    }
}

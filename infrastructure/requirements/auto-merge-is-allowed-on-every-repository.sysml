package AutoMergeIsAllowedOnEveryRepository {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement autoMergeIsAllowedOnEveryRepository {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::'stakeholder'; 'stakeholder' = "auto-merge-is-on"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-auto-merge-is-on"; }
        doc /* Auto-merge shall be allowed in every repository whose merge settings
             * this repository declares, so that a pull request that passes its
             * required checks merges by itself. */
        subject sys : System;
    }

    satisfy autoMergeIsAllowedOnEveryRepository by infrastructure;

    verification def test_auto_merge_is_allowed_on_every_repository {
        subject sys : System;
        objective { verify autoMergeIsAllowedOnEveryRepository; }
    }
}

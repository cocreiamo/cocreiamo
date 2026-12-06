package AutoMergeIsOn {
    private import Traceability::*;
    private import Structure::*;

    requirement autoMergeIsOn {
        doc /* A pull request that passes the required checks and the judge shall
             * merge by itself through auto-merge, so that
             * governance runs without the founder reviewing every
             * change. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-auto-merge-is-on"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-auto-merge-is-on), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection_auto_merge_is_on {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify autoMergeIsOn; }
    }
}

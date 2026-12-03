package ApplyOnlyFromMainAfterApproval {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R17'> applyOnlyFromMainAfterApproval {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0006"; }
        @Source { kind = SourceKind::adr; adr = "0021"; }
        doc /* A change shall be applied only from the main branch and
             * only after the maintainer has explicitly approved that
             * run, except a run whose plan has no destroy, no replace, no
             * import and no one-way door, which the pipeline approves
             * itself once the reviewer, who did not write the change, has
             * judged it positively (ADR 0021). */
        subject pipe : Pipeline;
    }

    satisfy applyOnlyFromMainAfterApproval by infrastructure.pipeline;

    verification def test_R17_apply_only_from_main_after_approval {
        subject sys : System;
        objective { verify applyOnlyFromMainAfterApproval; }
    }
}

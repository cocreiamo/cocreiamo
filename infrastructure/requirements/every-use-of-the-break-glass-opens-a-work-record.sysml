package EveryUseOfTheBreakGlassOpensAWorkRecord {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement everyUseOfTheBreakGlassOpensAWorkRecord {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools"; }
        doc /* Once a day every bypass of the rule of a main branch, every override of a branch rule, every ruleset changed by someone other than the pipeline and every grant of the access manager of the last day shall become a work record that names what and when and never who or why, read by an identity that sees one view of the audit log and nothing else of it; a source that cannot be read shall fail the run and never count as no use. */
        subject sys : System;
    }

    satisfy everyUseOfTheBreakGlassOpensAWorkRecord by infrastructure;

    verification def test_every_use_of_the_break_glass_opens_a_work_record {
        subject sys : System;
        objective { verify everyUseOfTheBreakGlassOpensAWorkRecord; }
    }

    verification def test_every_use_of_the_break_glass_opens_a_work_record_detects_violation {
        subject sys : System;
        objective { verify everyUseOfTheBreakGlassOpensAWorkRecord; }
    }

    verification def test_the_daily_read_of_the_break_glass_log_reads_one_view_only {
        subject sys : System;
        objective { verify everyUseOfTheBreakGlassOpensAWorkRecord; }
    }
}

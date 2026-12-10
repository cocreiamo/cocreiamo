package TheBreakGlassIsDrilledEveryQuarter {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theBreakGlassIsDrilledEveryQuarter {
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners"; }
        doc /* The break-glass of the owners shall have a runbook and a drill every three months, whose date is in the register of deadlines so that it becomes a work record before it is due; a way out never tested is assumed broken. */
        subject sys : System;
    }

    satisfy theBreakGlassIsDrilledEveryQuarter by infrastructure;

    verification def test_the_break_glass_is_drilled_every_quarter {
        subject sys : System;
        objective { verify theBreakGlassIsDrilledEveryQuarter; }
    }

    verification def test_the_break_glass_is_drilled_every_quarter_detects_violation {
        subject sys : System;
        objective { verify theBreakGlassIsDrilledEveryQuarter; }
    }
}

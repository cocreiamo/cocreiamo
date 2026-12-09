package ContextFilesFollowFixedOrder {
    private import Anima::*;
    private import Traceability::*;

    requirement contextFilesFollowFixedOrder {
        doc /* The source files of a context shall follow the order 00_schema, 10_types, 20_tables, 30_policies, 40_invariants, 50_views, 60_commands, 90_publish. */
        frame TenantsStartFastOnAStandardInstance::tenantsStartFastOnAStandardInstance;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A fixed order lets a person and an agent find a thing without searching and lets the build apply the files in one sequence."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_context_files_follow_fixed_order {
        subject sys : System;
        objective { verify contextFilesFollowFixedOrder; }
    }
}

package TableWithoutRowLevelSecurityFailsTheBuild {
    private import Anima::*;
    private import Traceability::*;

    requirement tableWithoutRowLevelSecurityFailsTheBuild {
        doc /* The build shall fail when a table lacks row level security. */
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A table without row level security shows every row to every role that may read it."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_table_without_row_level_security_fails_the_build {
        subject sys : System;
        objective { verify tableWithoutRowLevelSecurityFailsTheBuild; }
    }
}

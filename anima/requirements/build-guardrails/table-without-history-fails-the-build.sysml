package TableWithoutHistoryFailsTheBuild {
    private import Anima::*;
    private import Traceability::*;

    requirement tableWithoutHistoryFailsTheBuild {
        doc /* The build shall fail when a table lacks history. */
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Every change of a row must be recoverable, and a table without history cannot answer who changed what."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_table_without_history_fails_the_build {
        subject sys : System;
        objective { verify tableWithoutHistoryFailsTheBuild; }
    }
}

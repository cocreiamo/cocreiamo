package DeniedActionIsReportedNeverWorkedAround {
    private import Shared::*;
    private import Traceability::*;

    requirement deniedActionIsReportedNeverWorkedAround {
        doc /* An action refused by a check, a hook or a permission shall be
             * reported by the agent that attempted it, and no other route
             * with the same effect is taken. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-hooks-guard-the-agents-commands"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A refusal is a decision of a control; going around it defeats the control."; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies"; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy deniedActionIsReportedNeverWorkedAround by toolchain;

    verification def test_denied_action_is_reported_never_worked_around {
        subject tools : Toolchain;
        objective { verify deniedActionIsReportedNeverWorkedAround; }
    }
}

package AuthorisationsHaveScopeClassEnd {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R26'> authorisationsHaveScopeClassEnd {
        doc /* Every decision that grants a standing authorisation shall
             * state its scope, its class of action and an explicit end; a
             * decision that awaits the founder's confirmation grants
             * nothing and carries none of them. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-bulk-approval-of-the-audit-proposals"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A standing authorisation without scope and end grants more than was decided."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy authorisationsHaveScopeClassEnd by toolchain;

    verification def test_R26_authorisations_have_scope_class_end {
        subject tools : Toolchain;
        objective { verify authorisationsHaveScopeClassEnd; }
    }
}

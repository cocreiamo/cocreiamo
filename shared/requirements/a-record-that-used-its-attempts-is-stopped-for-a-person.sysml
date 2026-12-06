package ARecordThatUsedItsAttemptsIsStoppedForAPerson {
    private import Shared::*;
    private import Traceability::*;

    requirement aRecordThatUsedItsAttemptsIsStoppedForAPerson {
        doc /* The dispatcher shall stop a record whose runs reached the
             * attempt limit and open a record that asks a person to decide. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "A record that fails again and again spends the budget without end and must come to a person."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Proposal of 2026-12-06 for the founder's review; no measurement yet, the figure is set by the founder's answer. The count covers author runs of one record version.
        attribute maxAttemptsPerRecord : ScalarValues::Integer = 3;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute attemptsReachTheLimit : ScalarValues::Boolean;
        attribute recordIsStopped : ScalarValues::Boolean;
        require constraint edgeAttemptsReachTheLimit { attemptsReachTheLimit implies recordIsStopped }
        attribute founderReopensTheRecord : ScalarValues::Boolean;
        attribute attemptsStartAgain : ScalarValues::Boolean;
        require constraint edgeFounderReopensTheRecord { founderReopensTheRecord implies attemptsStartAgain }
        attribute recordIsRejectedByTheJudge : ScalarValues::Boolean;
        attribute countsAsAnAttempt : ScalarValues::Boolean;
        require constraint edgeRecordIsRejectedByTheJudge { recordIsRejectedByTheJudge implies countsAsAnAttempt }
    }

    satisfy aRecordThatUsedItsAttemptsIsStoppedForAPerson by toolchain;

    verification def test_a_record_that_used_its_attempts_is_stopped_for_a_person {
        subject tools : Toolchain;
        objective { verify aRecordThatUsedItsAttemptsIsStoppedForAPerson; }
    }
}

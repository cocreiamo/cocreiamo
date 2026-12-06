package CostPerWorkItemIsReadFromEndOfTaskNumbers {
    private import Shared::*;
    private import Traceability::*;

    requirement costPerWorkItemIsReadFromEndOfTaskNumbers {
        doc /* The cost of a work item shall be the tokens and the seconds of the end-of-task
             * numbers that its record carries, and be absent, never zero, when the record
             * carries no numbers or numbers that are not well formed. This measure belongs to the
             * work of agents and has no DORA name.
             * Information need: what does a delivered change cost in agent work.
             * Indicator: the tokens and seconds per work item of the period; decision criterion:
             * a rise over two consecutive periods without a rise of the work delivered opens a
             * work item to find its cause.
             * Derived measure: tokens and seconds per work item; function: the sum over the
             * agents of the numbers of the record.
             * Base measures: tokens and seconds of each agent; method: read the lot-close block
             * of the record; scale: ratio, counts. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::functional; rationale = "The cost of agent work must be visible to decide how to spend it."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 15939:2017"; clause = "A.2"; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
        // Unverified: the decision criteria name no number; the founder sets one after the
        // first periods of data.
    }

    satisfy costPerWorkItemIsReadFromEndOfTaskNumbers by toolchain;

    verification def test_cost_per_work_item_is_read_from_end_of_task_numbers {
        subject tools : Toolchain;
        objective { verify costPerWorkItemIsReadFromEndOfTaskNumbers; }
    }
}

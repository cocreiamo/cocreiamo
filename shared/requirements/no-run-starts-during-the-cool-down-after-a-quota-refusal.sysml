package NoRunStartsDuringTheCoolDownAfterAQuotaRefusal {
    private import Shared::*;
    private import Traceability::*;
    private import ISQ::*;
    private import SI::*;

    requirement noRunStartsDuringTheCoolDownAfterAQuotaRefusal {
        doc /* The dispatcher shall start no run for the time held by this
             * requirement after the model service refused a run for quota. */
        frame VendorOutage::vendorOutage;
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-agent-system-is-vendor-neutral"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Starting runs against a refusing service spends runner minutes and fills the records with failures."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Proposal of 2026-12-06 for the founder's review; no measurement yet, the figure is set by the founder's answer. Measured from the first refusal.
        attribute coolDownSeconds : ISQ::DurationValue = 3600 [SI::s];
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute coolDownPasses : ScalarValues::Boolean;
        attribute dispatchResumesOnTheNextEvent : ScalarValues::Boolean;
        require constraint edgeCoolDownPasses { coolDownPasses implies dispatchResumesOnTheNextEvent }
        attribute founderUsesTheSameQuota : ScalarValues::Boolean;
        attribute founderWorkIsNotStarved : ScalarValues::Boolean;
        require constraint edgeFounderUsesTheSameQuota { founderUsesTheSameQuota implies founderWorkIsNotStarved }
    }

    satisfy noRunStartsDuringTheCoolDownAfterAQuotaRefusal by toolchain;

    verification def test_no_run_starts_during_the_cool_down_after_a_quota_refusal {
        subject tools : Toolchain;
        objective { verify noRunStartsDuringTheCoolDownAfterAQuotaRefusal; }
    }
}

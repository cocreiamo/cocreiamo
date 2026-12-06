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
        // Proposal awaiting the founder's answer (open question 2); no measurement and no evidence yet, the figure is a starting value. Measured from the first refusal.
        attribute coolDownSeconds : ISQ::DurationValue = 3600 [SI::s];
    }

    satisfy noRunStartsDuringTheCoolDownAfterAQuotaRefusal by toolchain;

    verification def test_no_run_starts_during_the_cool_down_after_a_quota_refusal {
        subject tools : Toolchain;
        objective { verify noRunStartsDuringTheCoolDownAfterAQuotaRefusal; }
    }
}

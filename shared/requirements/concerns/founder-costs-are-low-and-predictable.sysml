package FounderCostsAreLowAndPredictable {
    private import Stakeholders::*;

    concern founderCostsAreLowAndPredictable {
        doc /* Founder, confirmed by the founder on 2026-12-03: "low and predictable costs". */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

package FounderCostsAreLowAndPredictable {
    private import Stakeholders::*;

    concern founderCostsAreLowAndPredictable {
        doc /* The founder wants costs that are low and predictable. */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

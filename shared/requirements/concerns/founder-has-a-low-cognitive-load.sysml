package FounderHasALowCognitiveLoad {
    private import Stakeholders::*;

    concern founderHasALowCognitiveLoad {
        doc /* Founder, confirmed by the founder on 2026-12-03: "low cognitive load (stable plans, one recommendation)". */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

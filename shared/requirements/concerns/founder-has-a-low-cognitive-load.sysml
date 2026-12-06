package FounderHasALowCognitiveLoad {
    private import Stakeholders::*;

    concern founderHasALowCognitiveLoad {
        doc /* The founder wants a low cognitive load: stable plans and one recommendation to answer at a time. */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

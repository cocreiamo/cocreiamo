package FounderKnowsTheStateWithoutAsking {
    private import Stakeholders::*;

    concern founderKnowsTheStateWithoutAsking {
        doc /* The founder wants to know the state of the work without asking: a digest and supervision that tell what is going on. */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

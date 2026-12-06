package FounderKnowsTheStateWithoutAsking {
    private import Stakeholders::*;

    concern founderKnowsTheStateWithoutAsking {
        doc /* Founder, confirmed by the founder on 2026-12-03: "knowing the state without asking (digest and supervision)". */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

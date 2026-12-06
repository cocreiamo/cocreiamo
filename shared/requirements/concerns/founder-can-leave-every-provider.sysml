package FounderCanLeaveEveryProvider {
    private import Stakeholders::*;

    concern founderCanLeaveEveryProvider {
        doc /* Founder, confirmed by the founder on 2026-12-03: "able to leave every provider". */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

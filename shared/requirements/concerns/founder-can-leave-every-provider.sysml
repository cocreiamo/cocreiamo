package FounderCanLeaveEveryProvider {
    private import Stakeholders::*;

    concern founderCanLeaveEveryProvider {
        doc /* The founder wants to be able to leave every provider without rebuilding what the organization does. */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

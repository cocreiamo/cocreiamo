package ChecksSayAtOnceWhatIsBroken {
    private import Stakeholders::*;

    concern checksSayAtOnceWhatIsBroken {
        doc /* Factory agents, confirmed by the founder on 2026-12-03: "checks that say at once what is broken". */
        subject organization : Organization;
        stakeholder agents : FactoryAgents;
    }
}

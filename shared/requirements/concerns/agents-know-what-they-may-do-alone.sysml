package AgentsKnowWhatTheyMayDoAlone {
    private import Stakeholders::*;

    concern agentsKnowWhatTheyMayDoAlone {
        doc /* Factory agents, confirmed by the founder on 2026-12-03: "a clear boundary of what they may do alone". */
        subject organization : Organization;
        stakeholder agents : FactoryAgents;
    }
}

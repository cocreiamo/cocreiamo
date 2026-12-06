package AgentsKnowWhatTheyMayDoAlone {
    private import Stakeholders::*;

    concern agentsKnowWhatTheyMayDoAlone {
        doc /* The factory agents want a clear boundary of what they may do alone. */
        subject organization : Organization;
        stakeholder agents : FactoryAgents;
    }
}

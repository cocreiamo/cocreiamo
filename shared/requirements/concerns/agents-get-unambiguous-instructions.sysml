package AgentsGetUnambiguousInstructions {
    private import Stakeholders::*;

    concern agentsGetUnambiguousInstructions {
        doc /* The factory agents want unambiguous instructions: one requirement, one source. */
        subject organization : Organization;
        stakeholder agents : FactoryAgents;
    }
}

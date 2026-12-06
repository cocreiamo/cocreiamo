package AgentsGetUnambiguousInstructions {
    private import Stakeholders::*;

    concern agentsGetUnambiguousInstructions {
        doc /* Factory agents, confirmed by the founder on 2026-12-03: "unambiguous instructions (one requirement, one source)". */
        subject organization : Organization;
        stakeholder agents : FactoryAgents;
    }
}

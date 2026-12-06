package UnstoppableAgent {
    private import Stakeholders::*;

    concern unstoppableAgent {
        doc /* The founder wants to stop every agent at once and wants no record to be stuck in a state. */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

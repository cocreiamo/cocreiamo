package SelfModification {
    private import Stakeholders::*;

    concern selfModification {
        doc /* The founder wants no agent to change the rules, workflows or rights that govern agents. */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

package ChecksSayAtOnceWhatIsBroken {
    private import Stakeholders::*;

    concern checksSayAtOnceWhatIsBroken {
        doc /* The factory agents want checks that say at once what is broken. */
        subject organization : Organization;
        stakeholder agents : FactoryAgents;
    }
}

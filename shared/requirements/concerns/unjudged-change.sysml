package UnjudgedChange {
    private import Stakeholders::*;

    concern unjudgedChange {
        doc /* The founder wants no change to reach the default branch without a fresh reader's verdict on the commit that merges. */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

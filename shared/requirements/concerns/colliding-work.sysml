package CollidingWork {
    private import Stakeholders::*;

    concern collidingWork {
        doc /* The founder wants no two runs, lots or people to change the same thing, and no run built on a record that has changed. */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

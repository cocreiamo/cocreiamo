package CollidingWork {
    private import Stakeholders::*;

    concern collidingWork {
        doc /* The founder wants no two runs, lots or people to change the same thing, no run built on a record that has changed, and parallel work that merges without conflicts. Confirmed by the founder on 2026-12-06 (decision 2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform): "tutto si come scritto qui sopra." */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

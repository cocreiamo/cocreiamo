package UnjudgedChange {
    private import Stakeholders::*;

    concern unjudgedChange {
        doc /* The founder wants no change to reach the default branch without a fresh reader's verdict on the commit that merges. Confirmed by the founder on 2026-12-06 (decision 2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform): "tutto si come scritto qui sopra." */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

package SelfModification {
    private import Stakeholders::*;

    concern selfModification {
        doc /* The founder wants no agent to change the rules, workflows or rights that govern agents. Confirmed by the founder on 2026-12-06 (decision 2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform): "tutto si come scritto qui sopra." */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

package UnstoppableAgent {
    private import Stakeholders::*;

    concern unstoppableAgent {
        doc /* The founder wants to stop every agent at once and wants no record to be stuck in a state. Confirmed by the founder on 2026-12-06 (decision 2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform): "tutto si come scritto qui sopra." */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

package StolenCredential {
    private import Stakeholders::*;

    concern stolenCredential {
        doc /* The founder wants no credential of an agent to be read from a run and used elsewhere. Confirmed by the founder on 2026-12-06 (decision 2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform): "tutto si come scritto qui sopra." */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

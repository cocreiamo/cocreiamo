package UntrustedInstruction {
    private import Stakeholders::*;

    concern untrustedInstruction {
        doc /* The founder wants no text written by a stranger or a dependency to become the instruction of an agent. Confirmed by the founder on 2026-12-06 (decision 2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform): "tutto si come scritto qui sopra." */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

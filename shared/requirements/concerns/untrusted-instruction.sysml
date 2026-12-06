package UntrustedInstruction {
    private import Stakeholders::*;

    concern untrustedInstruction {
        doc /* The founder wants no text written by a stranger or a dependency to become the instruction of an agent. */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

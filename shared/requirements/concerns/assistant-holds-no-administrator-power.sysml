package AssistantHoldsNoAdministratorPower {
    private import Stakeholders::*;

    concern assistantHoldsNoAdministratorPower {
        doc /* AI assistant, confirmed by the founder on 2026-12-03: "never holds administrator powers". */
        subject organization : Organization;
        stakeholder assistant : AiAssistant;
    }
}

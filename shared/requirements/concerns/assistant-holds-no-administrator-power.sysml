package AssistantHoldsNoAdministratorPower {
    private import Stakeholders::*;

    concern assistantHoldsNoAdministratorPower {
        doc /* The AI assistant never holds administrator powers. */
        subject organization : Organization;
        stakeholder assistant : AiAssistant;
    }
}

package TheAgentJobObtainsItsModelAccessFromAFederatedIdentity {
    private import Shared::*;
    private import Traceability::*;

    requirement theAgentJobObtainsItsModelAccessFromAFederatedIdentity {
        doc /* The job of an agent workflow shall obtain its access to the
             * model service from an identity federated with the forge, and
             * hold no stored credential of that service. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A federated identity issues a short access per job, and a stored credential lasts until someone rotates it."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
        assume constraint theModelIsReachableByAFederatedIdentityFromTheJobsOfTheForge { doc /* The model service accepts an identity federated with the jobs of the forge, which is to verify before design. */ }
    }

    satisfy theAgentJobObtainsItsModelAccessFromAFederatedIdentity by toolchain;

    verification def test_the_agent_job_obtains_its_model_access_from_a_federated_identity {
        subject tools : Toolchain;
        objective { verify theAgentJobObtainsItsModelAccessFromAFederatedIdentity; }
    }
}

package NoStoredCredentialForFederatedPlatform {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R15'> noStoredCredentialForFederatedPlatform {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0006"; }
        doc /* The pipeline shall authenticate to the platform that hosts
             * the state store and the key service with short-lived
             * federated credentials. No long-lived credential for that
             * platform shall be stored anywhere. */
        subject federation : IdentityFederation;
    }

    satisfy noStoredCredentialForFederatedPlatform by infrastructure.identityFederation;

    verification def test_R15_no_stored_credential_for_federated_platform {
        subject sys : System;
        objective { verify noStoredCredentialForFederatedPlatform; }
    }
}

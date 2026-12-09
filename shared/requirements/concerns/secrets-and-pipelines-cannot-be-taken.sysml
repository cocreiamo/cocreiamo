package SecretsAndPipelinesCannotBeTaken {
    private import Stakeholders::*;

    concern secretsAndPipelinesCannotBeTaken {
        doc /* Founder, confirmed by the founder on 2026-12-06: "the secrets and pipelines cannot be taken". */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}

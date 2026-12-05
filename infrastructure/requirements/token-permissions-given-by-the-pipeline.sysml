package TokenPermissionsGivenByThePipeline {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R42'> tokenPermissionsGivenByThePipeline {
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::adr; adr = "0020"; }
        doc /* The permissions of the tokens the pipeline uses on a
             * platform shall be a declaration, given to the tokens by
             * the pipeline when it applies and before it applies
             * anything, from one list that is the only place the
             * permissions are declared; a permission is added and never
             * removed that way, and a token that lost anything fails the
             * run. The credential that changes tokens shall change
             * tokens and nothing else, shall be read by the job that
             * applies only, and no unit of the bootstrap shall manage
             * these tokens. */
        subject pipe : Pipeline;
    }

    satisfy tokenPermissionsGivenByThePipeline by infrastructure.pipeline;

    verification def test_token_permissions_given_by_the_pipeline {
        subject sys : System;
        objective { verify tokenPermissionsGivenByThePipeline; }
    }
}

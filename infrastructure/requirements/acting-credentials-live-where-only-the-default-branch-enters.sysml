package ActingCredentialsLiveWhereOnlyTheDefaultBranchEnters {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement actingCredentialsLiveWhereOnlyTheDefaultBranchEnters {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0006"; }
        @Source { kind = SourceKind::adr; adr = "0013"; }
        doc /* A credential that can change a resource, promote or publish shall be a
             * secret of an Environment that only the default branch enters, never of
             * the repository or of the organization, so that code of another branch
             * never reaches it. */
        subject pipe : Pipeline;
    }

    satisfy actingCredentialsLiveWhereOnlyTheDefaultBranchEnters by infrastructure.pipeline;

    verification def test_acting_credentials_live_where_only_the_default_branch_enters {
        subject pipe : Pipeline;
        objective { verify actingCredentialsLiveWhereOnlyTheDefaultBranchEnters; }
    }
}

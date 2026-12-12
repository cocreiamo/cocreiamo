package TheCredentialsAreReadByNameOnly {
    private import Backstage::*;
    private import Traceability::*;

    requirement theCredentialsAreReadByNameOnly {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The configuration shall hold no credential: every secret value is a reference to an environment name. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The repository is public and a credential in it is a leaked credential."; }
        subject portal : Portal;
    }

    satisfy theCredentialsAreReadByNameOnly by backstage.portal;

    verification def test_the_credentials_are_read_by_name_only {
        subject portal : Portal;
        objective { verify theCredentialsAreReadByNameOnly; }
    }

    verification def test_the_credentials_are_read_by_name_only_detects_violation {
        subject portal : Portal;
        objective { verify theCredentialsAreReadByNameOnly; }
    }
}

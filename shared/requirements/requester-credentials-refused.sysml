package RequesterCredentialsRefused {
    private import Shared::*;
    private import Traceability::*;

    requirement requesterCredentialsRefused {
        doc /* The control of the owner of a protected resource shall refuse
             * an attempt to use it with the credentials of a requester that
             * is not authorised, and the owner runs this attempt
             * periodically. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-security-control-lives-with-the-owner-of-the-resource"; }
        @Characteristics { type = RequirementType::quality; rationale = "A protection that is never tried may not hold."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject owners : ResourceOwner;
    }

    satisfy requesterCredentialsRefused by owners;

    verification def test_requester_credentials_are_refused {
        subject tools : Toolchain;
        objective { verify requesterCredentialsRefused; }
    }
}

package HostedRunsRestrictOutboundTraffic {
    private import Shared::*;
    private import Traceability::*;

    requirement hostedRunsRestrictOutboundTraffic {
        doc /* Every hosted job shall reach only the network destinations its workflow
             * declares; any other attempt is blocked and reported. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "A compromised step cannot send data anywhere it likes."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy hostedRunsRestrictOutboundTraffic by toolchain;

    verification def test_hosted_runs_restrict_outbound_traffic {
        subject tools : Toolchain;
        objective { verify hostedRunsRestrictOutboundTraffic; }
    }
}

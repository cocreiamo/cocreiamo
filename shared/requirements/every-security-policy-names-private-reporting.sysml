package EverySecurityPolicyNamesPrivateReporting {
    private import Shared::*;
    private import Traceability::*;

    requirement everySecurityPolicyNamesPrivateReporting {
        doc /* Every security policy file of the repository shall send reporters to private reporting and state an acknowledgement within at most seven days. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-new-preventive-and-technology-skills-are-approved"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A reporter who finds no private channel reports in public; the promise that people keep, vulnerabilityReportIsTakenPrivatelyAndAcknowledged, starts from this text."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy everySecurityPolicyNamesPrivateReporting by toolchain;

    verification def test_every_security_policy_names_private_reporting {
        subject tools : Toolchain;
        objective { verify everySecurityPolicyNamesPrivateReporting; }
    }
}

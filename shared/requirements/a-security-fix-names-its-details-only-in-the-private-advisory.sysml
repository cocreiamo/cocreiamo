package ASecurityFixNamesItsDetailsOnlyInThePrivateAdvisory {
    private import Shared::*;
    private import Traceability::*;

    requirement aSecurityFixNamesItsDetailsOnlyInThePrivateAdvisory {
        doc /* A change that fixes a reported vulnerability shall name the private advisory by its identifier and write no detail of the vulnerability in a commit message, branch name, pull request, work record, test name or log of a public repository. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-adopt-the-security-workflows-of-the-gap-report"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A detail written before disclosure tells attackers what to use."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy aSecurityFixNamesItsDetailsOnlyInThePrivateAdvisory by toolchain;

    verification def test_a_security_fix_names_its_details_only_in_the_private_advisory {
        subject tools : Toolchain;
        objective { verify aSecurityFixNamesItsDetailsOnlyInThePrivateAdvisory; }
    }
}

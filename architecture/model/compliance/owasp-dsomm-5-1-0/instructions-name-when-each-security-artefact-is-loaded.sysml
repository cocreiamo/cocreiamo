/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Guidance / level 2, activity 364123db-b41c-431a-94a0-dfd8236b2daa, in the organization's words.
 *
 * Evidence: shared: generator-maps-sources-to-the-agent-tool, agents-and-roles-are-machine-readable
 * Gap: It depends on the rules and the threat model that the two work items write; loading is then checked in a sample session. Work: work/2026-12-04-write-security-rules-and-a-register-for-ai-agents.md (open)
 */
package DsommInstructionsNameWhenEachSecurityArtefactIsLoaded {
    private import Traceability::*;
    private import Structure::*;

    requirement instructionsNameWhenEachSecurityArtefactIsLoaded {
        doc /* The organization shall declare in its agent instructions which security artefact an agent loads at which step of the work. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "364123db-b41c-431a-94a0-dfd8236b2daa"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Skills already load by the paths a task touches; the security artefacts they would load are not yet written."; }
        subject organization : Organization;
    }

    verification def inspection_instructions_name_when_each_security_artefact_is_loaded {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify instructionsNameWhenEachSecurityArtefactIsLoaded; }
    }
}

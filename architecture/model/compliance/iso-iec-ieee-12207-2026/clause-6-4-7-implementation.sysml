/* ISO/IEC/IEEE 12207:2026, clause 6.4.7, in the organization's words.
 *
 * Evidence: skills running-a-lot (hand-back of the author), licensing-repositories, running-tests; requirements code-linted, comments-hold-no-dead-code-or-unowned-todo, every-file-licensed, staged-file-over-declared-size-is-refused; decision comments-say-only-what-the-code-cannot.
 * Gap: The feedback of implementation constraints to the design (a) is informal; the secrets scan is missing in .github (inventory DG-01). Work: work/2026-12-03-gaps-handed-to-other-repositories.md
 */
package Iso12207Clause647 {
    private import Traceability::*;
    private import Structure::*;

    requirement implementationProcess {
        doc /* The organization shall implement each system element to its design under constraints it states, and keep the evidence of the implementation. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.7"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.7 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The agents write the code and the configuration."; }
        subject organization : Organization;
    }

    verification def inspection_implementation_process {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify implementationProcess; }
    }
}

/* ISO/IEC/IEEE 12207:2026, clause 6.4.8, in the organization's words.
 *
 * Evidence: decisions a-lot-enters-its-integration-branch-as-one-commit, github-native-merge-queue-is-the-default, the-adopters-trial-gates-a-release; skill running-a-lot (integrating); requirements open-lots-do-not-change-the-same-file, workflows-checked-as-one.
 * Gap: Interfaces across repositories are checked only through the adopters' trial; no record of integration anomalies (e). Work: work/2026-12-03-gaps-handed-to-other-repositories.md
 */
package Iso12207Clause648 {
    private import Traceability::*;
    private import Structure::*;

    requirement integrationProcess {
        doc /* The organization shall integrate the elements in a planned order, check the interfaces, and record the anomalies it finds. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.8"; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Lots enter an integration branch and the merge queue."; }
        subject organization : Organization;
    }

    verification def validateIntegrationProcess {
        subject organization : Organization;
        objective { verify integrationProcess; }
    }
}

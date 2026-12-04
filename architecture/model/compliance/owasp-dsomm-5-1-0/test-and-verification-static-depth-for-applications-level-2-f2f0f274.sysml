/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Static depth for applications / level 2, activity f2f0f274-c1a0-4501-92fe-7fc4452bc8ad, in the organization's words.
 *
 * Evidence: shared: the-vulnerability-scan-fails-on-a-finding
 * Gap: No filter by the known-exploited list or by the score. Work: work/2026-12-04-triage-scanner-findings-with-suppressions-and-exploit-likelihood.md (open)
 */
package OwaspDsommF2f0f274 {
    private import Traceability::*;
    private import Structure::*;

    requirement findingsAreRankedByLikelihoodOfExploitation {
        doc /* The organization shall rank vulnerabilities by how likely their exploitation is, from a list of known exploited ones and a score of likelihood. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "f2f0f274-c1a0-4501-92fe-7fc4452bc8ad"; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Ranking tells which patch comes first."; }
        subject organization : Organization;
    }

    verification def validateFindingsAreRankedByLikelihoodOfExploitation {
        subject organization : Organization;
        objective { verify findingsAreRankedByLikelihoodOfExploitation; }
    }
}

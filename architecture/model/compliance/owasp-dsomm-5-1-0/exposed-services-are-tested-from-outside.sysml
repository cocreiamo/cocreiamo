/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Dynamic depth for infrastructure / level 2, activity a6c4cefb-a0b7-4787-8cc7-a0f96b4b00d8, in the organization's words.
 *
 * Evidence: infrastructure: watched-domains-match-owned-domains, one-list-of-the-sites; architecture stakeholder: security-control-with-the-owner
 * Gap: The periodic attack test is not scheduled and the discovery of names is not run. Work: work/2026-12-04-harden-and-probe-the-workers-and-the-sites.md (open)
 */
package DsommExposedServicesAreTestedFromOutside {
    private import Traceability::*;
    private import Structure::*;

    requirement exposedServicesAreTestedFromOutside {
        doc /* The organization shall test from outside which of its names and services are reachable, so that it finds those that were not meant to be. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "a6c4cefb-a0b7-4787-8cc7-a0f96b4b00d8"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Every public name is declared and watched; no test finds a name or a port that is not declared."; }
        subject organization : Organization;
    }

    verification def inspection_exposed_services_are_tested_from_outside {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify exposedServicesAreTestedFromOutside; }
    }
}

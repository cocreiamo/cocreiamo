/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Deployment / level 2, activity 0de465a6-55a7-4343-af79-948bb5ff10ba, in the organization's words.
 *
 * Evidence: shared: third-party-snapshots-are-refreshed-from-upstream; infrastructure: an-adopted-text-keeps-its-authors-licence
 * Gap: Criteria for the evaluation are not written; adoption records carry licence and version only. Work: work/2026-12-04-evaluate-a-component-before-adopting-it.md (open)
 */
package DsommSourceOfEachComponentIsEvaluatedBeforeTrust {
    private import Traceability::*;
    private import Structure::*;

    requirement sourceOfEachComponentIsEvaluatedBeforeTrust {
        doc /* The organization shall evaluate the source of each component it adopts, covering its maintainers and the risk of a lookalike name, before it trusts it. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "0de465a6-55a7-4343-af79-948bb5ff10ba"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The monorepo adopts forks and packages whose provenance matters."; }
        subject organization : Organization;
    }

    verification def inspection_source_of_each_component_is_evaluated_before_trust {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify sourceOfEachComponentIsEvaluatedBeforeTrust; }
    }
}

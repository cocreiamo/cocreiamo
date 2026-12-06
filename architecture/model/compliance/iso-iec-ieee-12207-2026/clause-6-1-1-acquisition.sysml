/* ISO/IEC/IEEE 12207:2026, clause 6.1.1, in the organization's words.
 *
 * Evidence: strategy/allowed-providers.md; strategy/dispensations.md; decisions licence-wording-and-the-admission-of-components, hostinger-is-admitted-for-now-the-first-dispensation, allowed-providers-include-fingerprintjs-and-ses; skill licensing-repositories; the acceptance and terms columns of the register of providers.
 * Gap: The register names the acceptance (decision and date) and where the terms are kept (a, d); the agreement is the provider's own terms, not copied (e). The server provider has no acceptance until it is chosen. Work: work/2026-12-03-supply-and-acquisition-records.md (done)
 */
package Iso12207Clause611 {
    private import Traceability::*;
    private import Structure::*;

    requirement acquisitionOfProductsAndServices {
        doc /* The organization shall acquire the providers, components and tools it depends on under its own rules: state what it needs, choose and accept the provider, keep the agreement and accept what is delivered. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.1.1"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.1.1 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The organization acquires providers, components and tools, and has its own rules for admitting them."; }
        subject organization : Organization;
    }

    verification def inspection_acquisition_of_products_and_services {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify acquisitionOfProductsAndServices; }
    }
}

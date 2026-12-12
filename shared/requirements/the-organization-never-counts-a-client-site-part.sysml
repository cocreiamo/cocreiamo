package TheOrganizationNeverCountsAClientSitePart {
    private import Shared::*;
    private import Traceability::*;

    requirement theOrganizationNeverCountsAClientSitePart {
        doc /* The count of the organization and the client sites' statement of
             * applicability shall each see only its own side: the first no
             * client-site component and no part of an evidence marked as the client
             * sites' part, the second only those; and a control whose condition
             * names a client-site component beside a component of the organization
             * marks its client-site part, or the check fails. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-client-sites-never-count-against-the-organization"; }
        @Characteristics { type = RequirementType::quality; rationale = "The client sites are worlds apart: a gap of a client site must not read as a gap of the organization, nor be hidden in it."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy theOrganizationNeverCountsAClientSitePart by toolchain;

    verification def test_the_organization_never_counts_a_client_site_part {
        subject tools : Toolchain;
        objective { verify theOrganizationNeverCountsAClientSitePart; }
    }
}

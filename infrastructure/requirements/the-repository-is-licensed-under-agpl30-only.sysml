package TheRepositoryIsLicensedUnderAgpl30Only {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theRepositoryIsLicensedUnderAgpl30Only {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0014"; }
        doc /* The repository shall be licensed under the GNU Affero General Public
             * License, version 3 only, with no added exception: the default licence
             * of every file shall be that one, and a file under another licence shall
             * be one of the adopted texts the repository names. */
        subject repo : Repository;
    }

    satisfy theRepositoryIsLicensedUnderAgpl30Only by infrastructure.repository;

    verification def test_the_repository_is_licensed_under_agpl_3_0_only {
        subject repo : Repository;
        objective { verify theRepositoryIsLicensedUnderAgpl30Only; }
    }
}

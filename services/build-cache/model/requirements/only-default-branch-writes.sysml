package OnlyDefaultBranchWrites {
    private import BuildCache::*;
    private import Traceability::*;

    requirement onlyDefaultBranchWrites {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Credentials shall be given only to a job that runs for the
             * default branch, and never for another branch, a tag or a
             * proposed change. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy onlyDefaultBranchWrites by buildCache.issuer;

    verification def test_only_default_branch_writes {
        subject issuer : Issuer;
        objective { verify onlyDefaultBranchWrites; }
    }
}

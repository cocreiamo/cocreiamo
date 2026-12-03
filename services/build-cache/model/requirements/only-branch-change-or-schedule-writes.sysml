package OnlyBranchChangeOrScheduleWrites {
    private import BuildCache::*;
    private import Traceability::*;

    requirement onlyBranchChangeOrScheduleWrites {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Credentials shall be given only to a job started by a change
             * of the default branch or by the schedule; a job started by
             * any other event shall be refused, whatever branch its token
             * names. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy onlyBranchChangeOrScheduleWrites by buildCache.issuer;

    verification def test_only_branch_change_or_schedule_writes {
        subject issuer : Issuer;
        objective { verify onlyBranchChangeOrScheduleWrites; }
    }
}

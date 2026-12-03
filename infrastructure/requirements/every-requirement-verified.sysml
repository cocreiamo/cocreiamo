package EveryRequirementVerified {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R4'> everyRequirementVerified {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0003"; }
        doc /* Every requirement in this model shall have at least one
             * verification, and every verification shall be an automated
             * test executed by the pipeline. */
        subject tools : Toolchain;
    }

    satisfy everyRequirementVerified by toolchain;

    verification def test_every_requirement_verified {
        subject tools : Toolchain;
        objective { verify everyRequirementVerified; }
    }
}

package MergeSettingsAsCode {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R49'> mergeSettingsAsCode {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0019"; }
        doc /* The merge settings of each repository of the platform shall
             * be declared in this repository, compared at every plan by
             * the identity that only reads, and set by the apply; the
             * identity that plans shall not be given the right to write
             * to read them. */
        subject sys : System;
    }

    satisfy mergeSettingsAsCode by infrastructure;

    verification def test_merge_settings_as_code {
        subject sys : System;
        objective { verify mergeSettingsAsCode; }
    }
}

package MissingSettingRefusesEveryone {
    private import BuildCache::*;
    private import Traceability::*;

    requirement missingSettingRefusesEveryone {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* When a setting of the service is absent, every request for
             * credentials shall fail and no credentials shall be given. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy missingSettingRefusesEveryone by buildCache.issuer;

    verification def test_missing_setting_refuses_everyone {
        subject issuer : Issuer;
        objective { verify missingSettingRefusesEveryone; }
    }
}

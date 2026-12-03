package NoKeyMaterialOutsideKeyService {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R14'> noKeyMaterialOutsideKeyService {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0005"; }
        doc /* No encryption key and no passphrase shall exist as a file,
             * a stored secret or a copy outside the key service. Access
             * to a key shall be granted and removed only through the
             * permissions of the key service. */
        subject keys : KeyService;
    }

    satisfy noKeyMaterialOutsideKeyService by infrastructure.keyService;

    verification def test_R14_no_key_material_outside_key_service {
        subject sys : System;
        objective { verify noKeyMaterialOutsideKeyService; }
    }
}

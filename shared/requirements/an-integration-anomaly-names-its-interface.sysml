package AnIntegrationAnomalyNamesItsInterface {
    private import Shared::*;
    private import Traceability::*;

    requirement anIntegrationAnomalyNamesItsInterface {
        doc /* The work check shall fail a work record that carries an integration that is not a problem
             * report, that is not of the form folder and interface, or that has no section Interface
             * saying what each side expected and what it got. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps"; }
        @Characteristics { type = RequirementType::functional; rationale = "An anomaly across two folders is found again only if the interface that failed is named."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy anIntegrationAnomalyNamesItsInterface by toolchain;

    verification def test_an_integration_anomaly_names_its_interface {
        subject tools : Toolchain;
        objective { verify anIntegrationAnomalyNamesItsInterface; }
    }
}

// The controls of the Secure Controls Framework domain RSK (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"high-risk-processing-needs-a-dpia-and-an-authority-consultation-before-it-starts": {
		"title": "No processing activity with a high residual risk starts before a DPIA verdict is recorded and, where residual risk stays High, the supervisory authority consultation is recorded."
		"scf": [
			"RSK-19"
		]
		"applies": {
			"all": [
				{
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "product"
						},
					]
				},
				{
					"fact": "processes-personal-data"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "highRiskProcessingNeedsADpiaAndAnAuthorityConsultationBeforeItStarts"
					"todo":        "One mise task parses the Art. 30 records (own controller record and processor record per client, in the private monorepo for client data) and fails if an activity lacks a DPIA verdict or has residual High without a consultation record; DPIA risk scoring uses the existing ISO/IEC 27005 3x3 register in architecture/risks/. Test: The mise task run in CI on every change to the records; fixtures with a missing verdict and with High residual without consultation must fail. Manual: founder confirms the verdict at each new activity and yearly."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "highRiskProcessingNeedsADpiaAndAnAuthorityConsultationBeforeItStarts"
					"todo":        "One mise task parses the Art. 30 records (own controller record and processor record per client, in the private monorepo for client data) and fails if an activity lacks a DPIA verdict or has residual High without a consultation record; DPIA risk scoring uses the existing ISO/IEC 27005 3x3 register in architecture/risks/. Test: The mise task run in CI on every change to the records; fixtures with a missing verdict and with High residual without consultation must fail. Manual: founder confirms the verdict at each new activity and yearly."
				},
			]
		}
		"params": {}
	}
}

// The controls of the Secure Controls Framework domain SAT (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"security-training-is-given-on-a-regular-cadence": {
		"title": "The founder and the agent skills receive role-based secure development training every quarter, with a record"
		"scf": [
			"SAT-05",
			"SAT-05.1",
			"SAT-05.2",
			"SAT-06",
		]
		"applies": {
			"component": "organization"
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "securityTrainingIsGivenOnARegularCadence"
					"todo":        "Implement the founder decision of 2026-12-06: agents are trained by skills updated after each incident; the founder by a recorded 20-minute session every quarter. Add a training record (date, topic, role) in work/ and a recurring deadline in the deadlines register that due.toml points to (infrastructure/deadlines.yaml) that opens a work record every 3 months; use free OpenSSF 'Secure Software Development' (LFD121) material for the topics. No training has been given yet, so the first session is still to be held. Verify: fitness function: recurring deadline entry in the deadlines register plus a check that the latest training record is under 100 days …"
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "securityTrainingIsGivenOnARegularCadence"
					"todo":        "Implement the founder decision of 2026-12-06: agents are trained by skills updated after each incident; the founder by a recorded 20-minute session every quarter. Add a training record (date, topic, role) in work/ and a recurring deadline in the deadlines register that due.toml points to (infrastructure/deadlines.yaml) that opens a work record every 3 months; use free OpenSSF 'Secure Software Development' (LFD121) material for the topics. No training has been given yet, so the first session is still to be held. Verify: fitness function: recurring deadline entry in the deadlines register plus a check that the latest training record is under 100 days …"
				},
			]
		}
		"params": {}
	}
	"the-founder-gets-security-training-every-three-months": {
		"title": "The founder receives security training at least every three months, and each session is recorded with its date."
		"scf": [
			"SAT-01",
			"SAT-02",
			"SAT-03",
			"SAT-05.1",
			"SAT-06.2",
		]
		"applies": {
			"any": [
				{
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "is-essential-or-important-entity"
						},
					]
				},
				{
					"component": "organization"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "test"
					"requirement": "theFounderGetsSecurityTrainingEveryThreeMonths"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "theFounderGetsSecurityTrainingEveryThreeMonths"
					"todo":        "Existing requirement. Dated session records kept in the repository; mise task training:check run by the weekly GitHub Actions workflow and the monthly review. Test: training:check fails when the newest dated training record is older than three months. The yearly tabletop record is checked by the same task."
				},
			]
		}
		"params": {}
	}
	"the-founders-training-covers-every-awareness-topic-each-year": {
		"title": "Within any twelve months the founder's training records cover every awareness topic: social engineering, authentication and passkeys, handling of client and personal data, data exposure, and device updates."
		"scf": [
			"SAT-04",
			"SAT-05",
			"SAT-06.1",
		]
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "organization"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "theFoundersTrainingCoversEveryAwarenessTopicEachYear"
			"todo":        "New requirement, a second verification of the training record format. A topic list is kept next to the records, and a mise task (training:topics, same family as training:check) reads the topic tags. Test: training:topics fails when any listed topic has no record in the last twelve months. Enforcement of passkeys on the identity provider is not part of this control. It belongs to the identity and authentication control, where the Workspace admin report is its test."
		}
		"params": {}
	}
}

// The controls of the Secure Controls Framework domain IRO (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-named-role-manages-every-incident-and-has-a-backup": {
		"title": "A named role manages every incident and has a recorded backup."
		"scf": [
			"IRO-06",
			"IRO-08",
			"IRO-11",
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
					"requirement": "aNamedRoleManagesEveryIncidentAndHasABackup"
					"todo":        "Role and backup stated in the incident skill; checked by records:check. Test: records:check fails if the skill does not name the role and a backup; yearly manual check that both are current."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "aNamedRoleManagesEveryIncidentAndHasABackup"
					"todo":        "Role and backup stated in the incident skill; checked by records:check. Test: records:check fails if the skill does not name the role and a backup; yearly manual check that both are current."
				},
			]
		}
		"params": {}
	}
	"a-written-procedure-notifies-authorities-and-clients-within-the-legal-clocks": {
		"title": "One written incident procedure (skill/runbook) with legal clocks (CRA and NIS2 24h early warning, 72h notification, intermediate report on request, GDPR 72h to the authority) is linked from SECURITY.md and tested yearly."
		"scf": [
			"IRO-01",
			"IRO-02",
			"IRO-04",
			"IRO-06",
			"IRO-16",
			"IRO-16.2",
			"IRO-22",
		]
		"applies": {
			"any": [
				{
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "product"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "processes-personal-data"
						},
					]
				},
				{
					"all": [
						{
							"any": [
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "is-essential-or-important-entity"
						},
					]
				},
				{
					"component": "client-site"
				},
				{
					"component": "organization"
				},
				{
					"component": "private-monorepo"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "aWrittenProcedureNotifiesAuthoritiesAndClientsWithinTheLegalClocks"
					"todo":        "Runbook and notification templates in shared/skills, linked from SECURITY.md; existence and link checked by a small test under shared/tests; yearly tabletop drill recorded as a work record. Test: Automated: the runbook exists, holds the 24h/72h/one-month fields, and SECURITY.md links it. Manual: yearly tabletop drill with timed 24h and 72h steps, recorded in work/."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "aWrittenProcedureNotifiesAuthoritiesAndClientsWithinTheLegalClocks"
					"todo":        "Runbook and notification templates in shared/skills, linked from SECURITY.md; existence and link checked by a small test under shared/tests; yearly tabletop drill recorded as a work record. Test: Automated: the runbook exists, holds the 24h/72h/one-month fields, and SECURITY.md links it. Manual: yearly tabletop drill with timed 24h and 72h steps, recorded in work/."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "aWrittenProcedureNotifiesAuthoritiesAndClientsWithinTheLegalClocks"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"clients-and-affected-people-are-told-without-undue-delay-of-an-incident-or-threat": {
		"title": "Client controllers and affected people are told without undue delay of a significant or high-risk incident or threat, with what they can do, via a DPA clause and a notice template."
		"scf": [
			"IRO-02",
			"IRO-06",
			"IRO-12",
			"IRO-16",
			"IRO-19",
		]
		"applies": {
			"any": [
				{
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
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
				},
				{
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "is-essential-or-important-entity"
						},
					]
				},
				{
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "is-essential-or-important-entity"
						},
					]
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "clientsAndAffectedPeopleAreToldWithoutUndueDelayOfAnIncidentOrThreat"
					"todo":        "Notice template in shared/skills plus a notification clause in the DPA template (processor, Art. 28 and 33(2)); work record per advisory. Test: Automated: records:check that the template and the DPA clause exist. Manual: each new DPA checked at signature; quarterly check of recipient notices after critical advisories."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "clientsAndAffectedPeopleAreToldWithoutUndueDelayOfAnIncidentOrThreat"
					"todo":        "Notice template in shared/skills plus a notification clause in the DPA template (processor, Art. 28 and 33(2)); work record per advisory. Test: Automated: records:check that the template and the DPA clause exist. Manual: each new DPA checked at signature; quarterly check of recipient notices after critical advisories."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "clientsAndAffectedPeopleAreToldWithoutUndueDelayOfAnIncidentOrThreat"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-closed-incident-has-a-postmortem-a-learning-or-a-reason": {
		"title": "Every closed incident leaves a postmortem, a learning or a stated reason."
		"scf": [
			"IRO-13"
		]
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind":        "test"
			"requirement": "everyClosedIncidentHasAPostmortemALearningOrAReason"
		}
		"params": {}
	}
	"every-incident-record-carries-classification-significance-and-report-clocks": {
		"title": "Every incident record carries its classification on the 3x3 scale, a significance decision, the awareness time, the Art. 33(5) facts, effects and action, and due dates for the progress and final reports (30 days)."
		"scf": [
			"IRO-02.4",
			"IRO-04",
			"IRO-14",
			"IRO-16",
			"IRO-16.1",
		]
		"applies": {
			"any": [
				{
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "processes-personal-data"
						},
					]
				},
				{
					"all": [
						{
							"any": [
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "is-essential-or-important-entity"
						},
					]
				},
				{
					"component": "organization"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyIncidentRecordCarriesClassificationSignificanceAndReportClocks"
					"todo":        "One incident schema checked by the existing work:check / records:check tool (shared:work_tool), extended with the required fields; runs on commit. Test: work:check fails an incident record lacking classification, significance, aware-at, Art. 33(5) fields on personal-data incidents, or a final-report due/link or reason."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyIncidentRecordCarriesClassificationSignificanceAndReportClocks"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"incident-evidence-is-preserved-hashed-and-encrypted-before-containment": {
		"title": "Incident evidence is preserved, hashed and encrypted before containment changes it."
		"scf": [
			"IRO-09"
		]
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "private-monorepo"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "incidentEvidenceIsPreservedHashedAndEncryptedBeforeContainment"
					"todo":        "Evidence list in the incident record, SOPS/KMS encryption, audit-log.yml schedule. Test: Manual check of the evidence list at each incident closure; automated health of audit-log.yml via the failed-scheduled-run requirement."
				},
				{
					"kind":        "pending"
					"planned":     "attestation"
					"requirement": "incidentEvidenceIsPreservedHashedAndEncryptedBeforeContainment"
					"todo":        "Evidence list in the incident record, SOPS/KMS encryption, audit-log.yml schedule. Test: Manual check of the evidence list at each incident closure; automated health of audit-log.yml via the failed-scheduled-run requirement."
				},
			]
		}
		"params": {}
	}
	"incident-reporting-contacts-are-published-and-reviewed-yearly": {
		"title": "Incident reporting contacts, including the security alias, are published in SECURITY.md and on the site, and reviewed yearly."
		"scf": [
			"IRO-16",
			"IRO-16.1",
			"IRO-16.2",
			"IRO-16.4",
			"IRO-19",
		]
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "organization"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "incidentReportingContactsArePublishedAndReviewedYearly"
					"todo":        "SECURITY.md and security.txt; www/tests/site-files.test.mjs extended to check the alias. Test: Test fails when SECURITY.md or the site files lack the alias; yearly manual review of the contact list."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "incidentReportingContactsArePublishedAndReviewedYearly"
					"todo":        "SECURITY.md and security.txt; www/tests/site-files.test.mjs extended to check the alias. Test: Test fails when SECURITY.md or the site files lack the alias; yearly manual review of the contact list."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "incidentReportingContactsArePublishedAndReviewedYearly"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
}

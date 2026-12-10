// The controls of the Secure Controls Framework domain PRM (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"development-infrastructure-security-requirements-are-documented-and-tested": {
		"title": "The security requirements of the development infrastructure are written once and each is enforced by a test"
		"scf": [
			"PRM-09",
			"TDA-06",
			"TDA-11.1",
		]
		"applies": {
			"any": [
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
					"requirement": "developmentInfrastructureSecurityRequirementsAreDocumentedAndTested"
					"todo":        "Add one short English policy 'Secure development environment' (ISO 27001 theme: secure development / technological controls) in shared/policy/ that lists, by link, the existing requirements for the development infrastructure (workflow hardening, pinned inputs, SOPS secrets, Cloudflare Access with Google, agent isolation) and names the test of each. Add a new requirement 'development-infrastructure-security-requirements-are-documented-and-each-has-a-test' so every NIST PO.1.1 example (endpoints, build, signing keys, access) maps to a requirement; then set verify to evidence on that policy. Verify: manual: quarterly check that the policy lists only requirements that exist, plus a proposed mise task that fails when a linked requirement file is …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "developmentInfrastructureSecurityRequirementsAreDocumentedAndTested"
					"todo":        "Add one short English policy 'Secure development environment' (ISO 27001 theme: secure development / technological controls) in shared/policy/ that lists, by link, the existing requirements for the development infrastructure (workflow hardening, pinned inputs, SOPS secrets, Cloudflare Access with Google, agent isolation) and names the test of each. Add a new requirement 'development-infrastructure-security-requirements-are-documented-and-each-has-a-test' so every NIST PO.1.1 example (endpoints, build, signing keys, access) maps to a requirement; then set verify to evidence on that policy. Verify: manual: quarterly check that the policy lists only requirements that exist, plus a proposed mise task that fails when a linked requirement file is …"
				},
			]
		}
		"params": {}
	}
	"lot-templates-carry-required-fields": {
		"title": "Every work record and project record carries its security and privacy impact fields before work starts, so impact is stated once, up front, and is checked on every commit."
		"scf": [
			"PRM-04",
			"PRM-07",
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
					"kind":        "test"
					"requirement": "lotTemplatesCarryRequiredFields"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "lotTemplatesCarryRequiredFields"
					"todo":        "The existing fitness function lot-templates-carry-required-fields (commit trigger), extended so the brief and record templates require the security and privacy impact headings; the new requirement text is added to that file rather than a second requirement. Test: test_lot_templates_carry_required_fields extended with a _detects_violation companion: a template or record without the impact fields fails the check. Existing requirement file read at shared/requirements/lot-templates-carry-required-fields.sysml; it covers templates but not yet the impact fields, so status is partial."
				},
			]
		}
		"params": {}
	}
}

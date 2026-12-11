// The controls of the Secure Controls Framework domain HRS (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"each-team-has-one-named-person-responsible-for-security": {
		"title": "Every life-cycle responsibility has a named role, reviewed each year"
		"scf": [
			"HRS-02",
			"HRS-04",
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
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "eachTeamHasOneNamedPersonResponsibleForSecurity"
					"todo":        "Roles exist only for agents (author, reviewer). Add the human roles of the life cycle (owner of security, release manager, incident handler, privacy contact) all held by the founder, in shared/roles/, and close the open decision on the named person responsible for security. Add a yearly review date to each role file with a check that fails when overdue (the period 'periodically' in the NIST text). Verify: fitness function: proposed mise task checking each role has a reviewed date under 12 months; manual: founder confirms …"
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "eachTeamHasOneNamedPersonResponsibleForSecurity"
					"todo":        "Roles exist only for agents (author, reviewer). Add the human roles of the life cycle (owner of security, release manager, incident handler, privacy contact) all held by the founder, in shared/roles/, and close the open decision on the named person responsible for security. Add a yearly review date to each role file with a check that fails when overdue (the period 'periodically' in the NIST text). Verify: fitness function: proposed mise task checking each role has a reviewed date under 12 months; manual: founder confirms …"
				},
			]
		}
		"params": {}
	}
	"only-the-reviewer-writes-the-verdict-and-the-findings-review": {
		"title": "No change reaches production without a second reader (the reviewer, never the author), or a recorded compensating control."
		"scf": [
			"HRS-11"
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
					"requirement": "onlyTheReviewerWritesTheVerdictAndTheFindingsReview"
				},
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "onlyTheReviewerWritesTheVerdictAndTheFindingsReview"
					"todo":        "Existing reviewer/verdict toolchain (review trigger) in the public monorepo; branch protection requiring review, checked for drift by drift.yml, extended to the private monorepo. Test: Existing verification test_only_the_reviewer_writes_the_verdict_and_the_findings_review (listed in shared/tests/pending.toml), plus a drift.yml branch-protection check for the private monorepo."
				},
			]
		}
		"params": {}
	}
}

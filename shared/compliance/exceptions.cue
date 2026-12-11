// The exceptions, each made only from the founder's words in a decision record
// (shared/skills/keeping-compliance/SKILL.md, rule 7).
package compliance

_triage: {
	decision:             "architecture/decisions/2026-12-09-the-readiness-triage-is-approved-as-recommended-and-the-structure-comes-first.md"
	words:                "«procediamo con approvo tutto come raccomandato»"
	owner_role:           "founder"
	compensating_control: "a-scorecard-check-we-cannot-act-on-is-a-declared-exception-with-its-reason"
	expires:              "2027-03-09"
}

exceptions: {
	"scorecard-code-review": _triage & {
		item:   "SC-Code-Review"
		reason: "The Scorecard counts approvals of recent changes and does not read the merge queue, where our changes are judged."
	}
	"scorecard-contributors": _triage & {
		item:   "SC-Contributors"
		reason: "One organisation cannot raise it; it measures nothing we can act on."
	}
	"scorecard-maintained": _triage & {
		item:   "SC-Maintained"
		reason: "It scores a repository low for its first 90 days; only time lifts it."
	}
	"scorecard-signed-releases": _triage & {
		item:   "SC-Signed-Releases"
		reason: "The Scorecard looks for signature files next to release assets; our releases carry an attestation of provenance by digest, which it does not read as a signature."
	}
}

part_exceptions: {
	"github-sign-in-outside-the-workspace": {
		control:              "every-administrator-signs-in-through-one-identity-provider"
		decision:             "architecture/decisions/2026-12-10-cloudflare-dashboard-sign-in-goes-through-the-workspace.md"
		owner_role:           "founder"
		reason:               "Single sign-on of a GitHub organization needs GitHub Enterprise Cloud; the organization is on the Team plan."
		compensating_control: "every-sign-in-to-an-organization-system-needs-multi-factor-authentication"
		words:                "«cloudflare ok facciamolo. github ok eccezione.»"
		expires:              "2027-12-10"
	}
}

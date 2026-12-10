// The controls of the Secure Controls Framework domain NET (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"work-devices-resolve-names-through-a-filtering-resolver": {
		"title": "Every work device resolves DNS names only through a filtering resolver that blocks known malicious domains."
		"scf": [
			"NET-17"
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
					"requirement": "workDevicesResolveNamesThroughAFilteringResolver"
					"todo":        "Cloudflare Gateway DNS policy (Zero Trust free tier) applied to all work devices via the WARP client; policy declared as code in infrastructure/. Test: Manual quarterly check of the Gateway DNS policy plus a test query to a known test-malware domain that must be blocked; to be automated later by a scheduled query against the Gateway API."
				},
				{
					"kind":        "pending"
					"planned":     "periodic"
					"requirement": "workDevicesResolveNamesThroughAFilteringResolver"
					"todo":        "Cloudflare Gateway DNS policy (Zero Trust free tier) applied to all work devices via the WARP client; policy declared as code in infrastructure/. Test: Manual quarterly check of the Gateway DNS policy plus a test query to a known test-malware domain that must be blocked; to be automated later by a scheduled query against the Gateway API."
				},
			]
		}
		"params": {}
	}
}

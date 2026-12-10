// The catalog Google SRE error budget policy: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"sre-error-budget": {
		"name":    "Google SRE error budget policy"
		"version": "workbook example policy, no version"
		"read":    "2026-12-09"
		"items": {
			"EBP-01": {
				"title":   "A service level objective is declared for each service, with its window"
				"level":   "must"
				"control": "every-service-has-a-declared-slo-and-is-measured-against-it"
			}
			"EBP-02": {
				"title":   "The budget left is read each week from counts, not from feeling"
				"level":   "must"
				"control": "every-service-has-a-declared-slo-and-is-measured-against-it"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"EBP-03": {
				"title":   "Budget not exhausted: changes and releases go on as usual"
				"level":   "must"
				"control": "no-feature-merges-while-a-blocker-is-open"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"EBP-04": {
				"title":   "Budget exhausted: only stabilisation, security fixes and the most urgent defects go out (the freeze)"
				"level":   "must"
				"control": "no-feature-merges-while-a-blocker-is-open"
			}
			"EBP-05": {
				"title":   "The freeze lifts when the written counts reach zero"
				"level":   "must"
				"control": "no-feature-merges-while-a-blocker-is-open"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"EBP-06": {
				"title":   "The exceptions to the freeze are listed beforehand: a cause outside the service, users out of scope, errors counted wrongly"
				"level":   "must"
				"control": "no-feature-merges-while-a-blocker-is-open"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"EBP-07": {
				"title":   "One incident that eats a large share of the budget needs a postmortem with a top-priority action"
				"level":   "should"
				"control": "a-budget-heavy-incident-or-outage-class-becomes-a-p0-work-item"
			}
			"EBP-08": {
				"title":   "One class of outage that eats a large share over a quarter needs a top-priority item in the next plan"
				"level":   "should"
				"control": "a-budget-heavy-incident-or-outage-class-becomes-a-p0-work-item"
			}
			"EBP-09": {
				"title":   "A disagreement on how the budget is counted goes to one named decider"
				"level":   "must"
				"control": "a-dispute-on-a-readiness-count-is-decided-by-one-named-decider"
			}
		}
	}
}

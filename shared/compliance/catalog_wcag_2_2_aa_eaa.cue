// The catalog WCAG 2.2 level A and AA, and the European Accessibility Act duties of service providers: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"wcag-2.2-aa-eaa": {
		"name":    "WCAG 2.2 level A and AA, and the European Accessibility Act duties of service providers"
		"version": "WCAG 2.2 (W3C Recommendation 2024-12-12), Directive (EU) 2019/882"
		"read":    "2026-12-09"
		"items": {
			"WCAG-1.1.1": {
				"title":   "Non-text Content"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-1.2.1": {
				"title":   "Audio-only and Video-only (Prerecorded)"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-1.2.2": {
				"title":   "Captions (Prerecorded)"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-1.2.3": {
				"title":   "Audio Description or Media Alternative (Prerecorded)"
				"level":   "level-a"
				"control": "every-site-passes-the-wcag-2-2-aa-manual-review-before-release"
			}
			"WCAG-1.2.4": {
				"title":   "Captions (Live)"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-manual-review-before-release"
			}
			"WCAG-1.2.5": {
				"title":   "Audio Description (Prerecorded)"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-manual-review-before-release"
			}
			"WCAG-1.3.1": {
				"title":   "Info and Relationships"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-1.3.2": {
				"title":   "Meaningful Sequence"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-1.3.3": {
				"title":   "Sensory Characteristics"
				"level":   "level-a"
				"control": "every-site-passes-the-wcag-2-2-aa-manual-review-before-release"
			}
			"WCAG-1.3.4": {
				"title":   "Orientation"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-1.3.5": {
				"title":   "Identify Input Purpose"
				"level":   "level-aa"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-1.4.1": {
				"title":   "Use of Color"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-1.4.2": {
				"title":   "Audio Control"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-1.4.3": {
				"title":   "Contrast (Minimum)"
				"level":   "level-aa"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-1.4.4": {
				"title":   "Resize Text"
				"level":   "level-aa"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-1.4.5": {
				"title":   "Images of Text"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-manual-review-before-release"
			}
			"WCAG-1.4.10": {
				"title":   "Reflow"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-1.4.11": {
				"title":   "Non-text Contrast"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-1.4.12": {
				"title":   "Text Spacing"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-1.4.13": {
				"title":   "Content on Hover or Focus"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-2.1.1": {
				"title":   "Keyboard"
				"level":   "level-a"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-2.1.2": {
				"title":   "No Keyboard Trap"
				"level":   "level-a"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-2.1.4": {
				"title":   "Character Key Shortcuts"
				"level":   "level-a"
				"control": "built-site-output-has-no-gesture-motion-timing-or-shortcut-barrier"
			}
			"WCAG-2.2.1": {
				"title":   "Timing Adjustable"
				"level":   "level-a"
				"control": "built-site-output-has-no-gesture-motion-timing-or-shortcut-barrier"
			}
			"WCAG-2.2.2": {
				"title":   "Pause, Stop, Hide"
				"level":   "level-a"
				"control": "built-site-output-has-no-gesture-motion-timing-or-shortcut-barrier"
			}
			"WCAG-2.3.1": {
				"title":   "Three Flashes or Below Threshold"
				"level":   "level-a"
				"control": "built-site-output-has-no-gesture-motion-timing-or-shortcut-barrier"
			}
			"WCAG-2.4.1": {
				"title":   "Bypass Blocks"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-2.4.2": {
				"title":   "Page Titled"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-2.4.3": {
				"title":   "Focus Order"
				"level":   "level-a"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-2.4.4": {
				"title":   "Link Purpose (In Context)"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-2.4.5": {
				"title":   "Multiple Ways"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-2.4.6": {
				"title":   "Headings and Labels"
				"level":   "level-aa"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-2.4.7": {
				"title":   "Focus Visible"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-2.4.11": {
				"title":   "Focus Not Obscured (Minimum)"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-2.5.1": {
				"title":   "Pointer Gestures"
				"level":   "level-a"
				"control": "built-site-output-has-no-gesture-motion-timing-or-shortcut-barrier"
			}
			"WCAG-2.5.2": {
				"title":   "Pointer Cancellation"
				"level":   "level-a"
				"control": "built-site-output-has-no-gesture-motion-timing-or-shortcut-barrier"
			}
			"WCAG-2.5.3": {
				"title":   "Label in Name"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-2.5.4": {
				"title":   "Motion Actuation"
				"level":   "level-a"
				"control": "built-site-output-has-no-gesture-motion-timing-or-shortcut-barrier"
			}
			"WCAG-2.5.7": {
				"title":   "Dragging Movements"
				"level":   "level-aa"
				"control": "built-site-output-has-no-gesture-motion-timing-or-shortcut-barrier"
			}
			"WCAG-2.5.8": {
				"title":   "Target Size (Minimum)"
				"level":   "level-aa"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-3.1.1": {
				"title":   "Language of Page"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-3.1.2": {
				"title":   "Language of Parts"
				"level":   "level-aa"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-3.2.1": {
				"title":   "On Focus"
				"level":   "level-a"
				"control": "every-site-passes-the-wcag-2-2-aa-manual-review-before-release"
			}
			"WCAG-3.2.2": {
				"title":   "On Input"
				"level":   "level-a"
				"control": "every-site-passes-the-wcag-2-2-aa-manual-review-before-release"
			}
			"WCAG-3.2.3": {
				"title":   "Consistent Navigation"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-3.2.4": {
				"title":   "Consistent Identification"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-3.2.6": {
				"title":   "Consistent Help"
				"level":   "level-a"
				"control": "every-site-passes-the-wcag-2-2-aa-browser-behaviour-tests"
			}
			"WCAG-3.3.1": {
				"title":   "Error Identification"
				"level":   "level-a"
				"control": "every-site-passes-the-wcag-2-2-aa-manual-review-before-release"
			}
			"WCAG-3.3.2": {
				"title":   "Labels or Instructions"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-3.3.3": {
				"title":   "Error Suggestion"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-manual-review-before-release"
			}
			"WCAG-3.3.4": {
				"title":   "Error Prevention (Legal, Financial, Data)"
				"level":   "level-aa"
				"control": "every-site-passes-the-wcag-2-2-aa-manual-review-before-release"
			}
			"WCAG-3.3.7": {
				"title":   "Redundant Entry"
				"level":   "level-a"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"WCAG-3.3.8": {
				"title":   "Accessible Authentication (Minimum)"
				"level":   "level-aa"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"WCAG-4.1.3": {
				"title":   "Status Messages"
				"level":   "level-aa"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"EAA-4-5": {
				"title":   "Whether the exemption of microenterprises from the service requirements applies to the organization is decided and recorded"
				"level":   "eaa"
				"control": "the-scope-decisions-of-the-regulations-are-recorded-and-reviewed-yearly"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				}
			}
			"EAA-A1-III-b": {
				"title":   "Information about how a service works is available in more than one sensory channel and in understandable text formats"
				"level":   "eaa"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				}
			}
			"EAA-A1-III-c": {
				"title":   "Websites and online applications are perceivable, operable, understandable and robust"
				"level":   "eaa"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "private-monorepo"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				}
			}
			"EAA-A1-III-d": {
				"title":   "Support services give accessibility information in accessible ways"
				"level":   "eaa"
				"control": "every-site-publishes-a-current-accessibility-statement-with-a-reachable-support-channel"
				"narrows": {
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
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				}
			}
			"EAA-A1-IV-g1": {
				"title":   "E-commerce services give accessibility information about the products and services sold"
				"level":   "eaa"
				"control": "an-online-sale-is-offered-only-with-accessible-identification-payment-and-product"
				"narrows": {
					"all": [
						{
							"component": "client-site"
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				}
			}
			"EAA-A1-IV-g2": {
				"title":   "Identification, security and payment functions of an e-commerce service are accessible"
				"level":   "eaa"
				"control": "an-online-sale-is-offered-only-with-accessible-identification-payment-and-product"
				"narrows": {
					"all": [
						{
							"component": "client-site"
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
						{
							"fact": "takes-payments"
						},
					]
				}
			}
			"EAA-13-2": {
				"title":   "Information on how the service meets the accessibility requirements (Annex V) is public and kept while the service runs"
				"level":   "eaa"
				"control": "every-site-publishes-a-current-accessibility-statement-with-a-reachable-support-channel"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "private-monorepo"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				}
			}
			"EAA-13-3": {
				"title":   "Procedures keep the service in conformity as it changes"
				"level":   "eaa"
				"control": "every-site-passes-the-automated-wcag-2-2-aa-scan-on-every-change"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "private-monorepo"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				}
			}
			"EAA-13-4": {
				"title":   "On non-conformity, corrective measures are taken and the national authorities are informed"
				"level":   "eaa"
				"control": "an-accessibility-non-conformity-is-corrected-and-notified-to-the-authority"
			}
			"EAA-13-5": {
				"title":   "Information is given to the competent authority on reasoned request"
				"level":   "eaa"
				"control": "an-accessibility-non-conformity-is-corrected-and-notified-to-the-authority"
			}
			"EAA-14-2": {
				"title":   "Any claim of fundamental alteration or disproportionate burden is assessed and documented"
				"level":   "eaa"
				"control": "accessibility-exemptions-are-never-claimed-without-a-documented-assessment"
				"narrows": {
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
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				}
			}
			"EAA-14-5": {
				"title":   "An assessment of disproportionate burden is renewed on change and at least every five years"
				"level":   "eaa"
				"control": "accessibility-exemptions-are-never-claimed-without-a-documented-assessment"
				"narrows": {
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
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				}
			}
			"EAA-14-8": {
				"title":   "The authorities are informed when the organization relies on fundamental alteration or disproportionate burden"
				"level":   "eaa"
				"control": "accessibility-exemptions-are-never-claimed-without-a-documented-assessment"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"not": {
								"fact": "is-a-microenterprise-under-the-eaa"
							}
						},
					]
				}
			}
		}
	}
}

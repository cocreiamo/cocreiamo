package inhouse

inHouse: "shared/tools/src/bin/compliance.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Computes the applicability and the status of every readiness item from the facts, gates a pull request that makes an item apply unmet or weakens one, and writes the OSCAL component definition, the OSCAL assessment results and the statement of applicability"
	reason:     "No tool evaluates conditions over our own facts (CUE facts, the tracked tree, the test titles of the models) and emits OSCAL: compliance-trestle authors and validates OSCAL in Python, which new logic may not be; Lula is early and changing; C2P maps rules to Kubernetes policy engines; complyctl scans hosts through plugins. The mapping is typed CUE (shared/compliance) and the output follows the NIST OSCAL v1.2.3 schemas; SCF ids are cited, never copied (Creative Commons Attribution-NoDerivatives 4.0)"
	alternatives: [
		{name: "OSCAL compliance-trestle", url: "https://github.com/oscal-compass/compliance-trestle", read: "2026-12-10"},
		{name: "Lula (Defense Unicorns)", url: "https://github.com/defenseunicorns/lula", read: "2026-12-10"},
		{name: "OSCAL Compass compliance-to-policy (C2P)", url: "https://github.com/oscal-compass/compliance-to-policy", read: "2026-12-10"},
		{name: "complyctl (ComplyTime)", url: "https://github.com/complytime/complyctl", read: "2026-12-10"},
		{name: "NIST OSCAL JSON schemas v1.2.3", url: "https://github.com/usnistgov/OSCAL/releases", read: "2026-12-10"},
		{name: "oscal-bindings (npm)", url: "https://www.npmjs.com/package/oscal-bindings", read: "2026-12-10"},
		{name: "Secure Controls Framework 2026.4 and its terms", url: "https://securecontrolsframework.com/terms-conditions/", read: "2026-12-10"},
	]
}

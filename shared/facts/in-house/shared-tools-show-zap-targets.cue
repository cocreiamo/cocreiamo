package inhouse

inHouse: "shared/tools/src/bin/show-zap-targets.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Prints the public addresses the ZAP baseline scans, from the Worker facts; the one copy of the list"
	reason:     "the ZAP automation framework takes addresses from a plan file but has nothing that derives them from our Worker facts, so one typed command writes the list once (the duplicate in .github/tools was deleted by the census)"
	alternatives: [
		{name: "ZAP automation framework", url: "https://www.zaproxy.org/docs/automate/automation-framework/", read: "2026-12-10"},
	]
}

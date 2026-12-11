package inhouse

inHouse: "infrastructure/tools/src/models/by-hand.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Reads the register of things configured by hand and the deadlines, with typed accessors"
	reason:     "A guard, kept by the decision of 2026-12-10: the register is our own format and no tool reads it"
	alternatives: [
		{name: "OSCAL catalogs", url: "https://github.com/oscal-compass/compliance-trestle", read: "2026-12-10"},
	]
}

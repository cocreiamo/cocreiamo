package inhouse

inHouse: "infrastructure/tools/src/models/cell-inputs.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Checks that the inputs of every cell have the typed structure and every value is encrypted"
	reason:     "A guard, kept by the decision of 2026-12-10: it is the only test that an inputs file holds no value in clear; sops filestatus and gitleaks do not know the structure of a cell"
	alternatives: [
		{name: "sops filestatus", url: "https://github.com/getsops/sops", read: "2026-12-10"},
		{name: "gitleaks", url: "https://github.com/gitleaks/gitleaks", read: "2026-12-10"},
	]
}

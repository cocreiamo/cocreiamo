package inhouse

inHouse: "architecture/tools/src/bin/model-sources.ts": {
	verdict:     "shrink"
	owner_role:  "platform"
	purpose:     "Checks that every requirement of the architecture model names a source (a decision, a standard clause or a stakeholder) and prints the compliance matrix"
	keeps:       "only the rules particular to this folder: a decision source names a file of decisions/, a clause source has an applicability"
	replaced_by: "the one reader of the SysML export and the one set of source rules of shared/core (the local copies of sysml.ts and trace.ts are deleted)"
	remaining:   ""
	alternatives: [
		{name: "SysML v2 Pilot Implementation JSON export, read by shared/core", url: "https://github.com/Systems-Modeling/SysML-v2-Pilot-Implementation", read: "2026-12-10"},
	]
}

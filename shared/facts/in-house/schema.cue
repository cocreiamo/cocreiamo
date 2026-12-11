// Every in-house component of the monorepo: each typed command (a file of a bin/ folder) and each
// Worker. A component is built only when no adopted tool, official schema, maintained open-source
// tool or named pattern fits; the entry says what was considered and the verdict
// (shared/skills/adopting-before-building/SKILL.md). The contract test
// shared/tools/tests/tree/in-house.test.ts fails on a component with no entry, an entry that points at
// nothing, and an entry under review past its next_check.
//
// One entry per file of this folder, named from its key (requirement aRegisterEveryLaneAddsToHoldsOneEntryPerFile):
// two changes that add or judge different components never edit the same file.
package inhouse

#Alternative: {
	name: string & !=""
	// The documentation page read, and the day it was read.
	url:  =~"^https://"
	read: =~"^[0-9]{4}-[0-9]{2}-[0-9]{2}$"
}

#Role: "platform" | "product"

#Common: {
	purpose:      string & !=""
	owner_role:   #Role
	alternatives: [...#Alternative]
	// Open, so each verdict adds its own fields.
	...
}

// Built: nothing considered fits; the reason says why, and a port with one thin adapter is preferred.
#Built: {
	#Common
	verdict:      "build"
	reason:       string & !=""
	alternatives: [#Alternative, ...#Alternative]
}

// To be replaced by the adopted tool; the component is removed when the replacement lands.
#Adopted: {
	#Common
	verdict:      "adopt"
	replaced_by:  string & !=""
	alternatives: [#Alternative, ...#Alternative]
}

// Not yet judged. The date is the last day the entry may stay under review (the census of
// 2027-01-10 at the latest).
#UnderReview: {
	#Common
	verdict:    "under-review"
	next_check: =~"^[0-9]{4}-[0-9]{2}-[0-9]{2}$" & <="2027-01-10"
}

// Smaller than it was: a vendor tool or library covers part of it; `keeps` is what stays in-house and
// why, `replaced_by` what covers the rest, and `remaining` what is still to be removed (empty when done).
#Shrink: {
	#Common
	verdict:      "shrink"
	keeps:        string & !=""
	replaced_by:  string & !=""
	remaining:    string
	alternatives: [#Alternative, ...#Alternative]
}

#Entry: #Built | #Adopted | #UnderReview | #Shrink

// The key is the path of the entry point from the root of the monorepo.
inHouse: [=~"^[a-z0-9._/-]+$"]: #Entry

_seed: #UnderReview & {
	owner_role: "platform"
	next_check: "2027-01-10"
}

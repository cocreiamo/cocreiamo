// The shape of compliance as code (shared/skills/keeping-compliance/SKILL.md). Nothing here holds a
// status or an applicability: both are computed by `mise run compliance:check` from the facts of the
// organization. A field this schema does not declare is an error of `cue export`, so a status, an
// `applicable = false` or an exception written on an item cannot be committed.
package compliance

import "list"

#Date: =~"^[0-9]{4}-[0-9]{2}-[0-9]{2}$"
#Slug: =~"^[a-z0-9][a-z0-9-]*$"
#Role: "founder" | "platform" | "product"
#Url:  =~"^https://"

// The founder's own words, quoted from the chat, in the form every decision record uses.
#Words: =~"«.+»"

// A decision record of the founder, by path.
#Decision: =~"^architecture/decisions/[0-9a-z-]+\\.md$"

// Where a component lives (edge case K). Client-site evidence never names a client in public.
#Scope: "organization" | "public-monorepo" | "private-monorepo" | "client-sites" | "products"

// An OSCAL component definition: a kind of thing the organization has. A control attaches to it
// by naming it in its condition, so a new instance in the facts brings its controls with it.
#Component: {
	title:       string & !=""
	scope:       #Scope
	observed_by: #Observation
}

// How the facts reveal the instances of a component: a repository of shared/facts by name, a set of the facts,
// `files` the tree of the public monorepo (paths are globs from the root).
#Observation: {repository: =~"^[a-z0-9][a-z0-9-]*$"} |
	{facts: "sites" | "clients" | "environment-secrets" | "in-house" | "organization"} |
	{files: [string, ...string]}

components: [#Slug]: #Component

// A detector reads the tree for a thing a negative fact denies or an applicability needs (edge F).
#Detector: {
	title: string & !=""
	// Globs of the files read, from the root of the public monorepo; third_party is never read.
	files: [string, ...string]
	// A regular expression a file's text must match for a hit; absent, the file existing is a hit.
	pattern?: string & !=""
}

detectors: [#Slug]: #Detector

// A fact no code can derive (edge E): asked of the founder, answered by a decision record. While it
// is only asked, a condition that reads it is unknown, and an unknown applicability counts as
// applicable: the conservative side.
#Fact: {
	question: string & !=""
	// Detectors that contradict a `false` answer (edge F): a hit fails the check.
	contradicted_by: [...or([for k, _ in detectors {k}])]
	state:           "asked"
} | {
	question:        string & !=""
	contradicted_by: [...or([for k, _ in detectors {k}])]
	state:           "answered"
	value:           bool
	decision:        #Decision
	review_by:       #Date
}

facts: [#Slug]: #Fact

// A typed condition over the facts. Three-valued: a fact still asked is unknown.
#Condition: {component: or([for k, _ in components {k}])} |
	{fact: or([for k, _ in facts {k}])} |
	{detected: or([for k, _ in detectors {k}])} |
	{all: [#Condition, #Condition, ...#Condition]} |
	{any: [#Condition, #Condition, ...#Condition]} |
	{not: #Condition}

// The kinds of evidence a control can have; the engine computes met or unmet from each.
#EvidenceKind: "test" | "scorecard" | "attestation" | "provider" | "by-hand" | "periodic" | "expiry" | "private"

#Evidence: {
	// A requirement whose test and failing companion exist (edges H and G of a part); main only
	// holds what CI passed, so existing on main is passing.
	kind:        "test"
	requirement: =~"^[a-z][A-Za-z0-9]*$"
} | {
	kind:  "scorecard"
	check: string & !=""
} | {
	// A human act (edge A), met while the attestation is fresh.
	kind:        "attestation"
	attestation: or([for k, _ in attestations {k}])
} | {
	// A control inherited from a provider (edge B).
	kind:     "provider"
	provider: or([for k, _ in providers {k}])
} | {
	// External state no API reads (edge C): the entry of infrastructure/configured-by-hand.yaml and a
	// dated verification by a person.
	kind:        "by-hand"
	entry:       string & !=""
	attestation: or([for k, _ in attestations {k}])
} | {
	// Point-in-time evidence (edge D): the last successful run of a workflow, within the cadence.
	kind:         "periodic"
	workflow:     string & !=""
	cadence_days: int & >0
} | {
	// A time-based fact computed from its source at each run (edge O).
	kind:     "expiry"
	source:   "tls-certificate"
	host:     =~"^[a-z0-9.-]+$"
	min_days: int & >0
} | {
	// Evidence kept in the private monorepo or a CI artefact, referenced by digest (edge L).
	kind:   "private"
	record: or([for k, _ in private_records {k}])
} | {
	// An item only partly automatable (edge G): met when every part is met.
	kind:  "parts"
	parts: [#Evidence, #Evidence, ...#Evidence]
} | {
	// The client sites' part of a control the organization has too: each client project's own
	// statement of applicability counts it, the organization's never does (architecture/decisions/2026-12-10-client-sites-never-count-against-the-organization.md).
	kind:     "client-sites"
	evidence: #Evidence
} | {
	// One part excepted by a record of part_exceptions (edge I): the item is excepted, never met, only while
	// the exception is fresh and every other part is met.
	kind:           "excepted"
	part_exception: or([for k, _ in part_exceptions {k}])
} | {
	// No evidence exists yet: always unmet, and says what to build.
	kind:        "pending"
	planned:     #EvidenceKind
	requirement: =~"^[a-z][A-Za-z0-9]*$"
	todo:        string & !=""
}

// A parameter of a control set by several frameworks (edge J): the strictest value wins, as an OSCAL
// profile's set-parameters would write it.
#Parameter: {
	title:     string & !=""
	strictest: "min" | "max"
	by_framework: [string]: number
	value: [
		if strictest == "max" {list.Max([for _, v in by_framework {v}])},
		if strictest == "min" {list.Min([for _, v in by_framework {v}])},
	][0]
}

// One control of the organization's single set.
#Control: {
	title: string & !=""
	// Secure Controls Framework ids as published (Creative Commons Attribution-NoDerivatives 4.0, cited, never changed).
	scf:      [...=~"^[A-Z]{3}-[0-9]{2}(\\.[0-9]+)?$"]
	applies:  #Condition
	evidence: #Evidence
	params: [#Slug]: #Parameter
}

controls: [#Slug]: #Control

// A lookup, not a disjunction of every name: the second is quadratic in the evaluator.
_controlNames: close({for k, _ in controls {(k): true}})

// A catalog keeps its framework's items and numbering (edge N: versioned).
#Item: {
	title:   string & !=""
	level:   string & !=""
	control: #Slug
	_known:  _controlNames[control] & true
	// A narrower condition for this item than its control's.
	narrows?: #Condition
}

#Catalog: {
	name:    string & !=""
	version: string & !=""
	read:    #Date
	items: [string]: #Item
}

catalogs: [#Slug]: #Catalog

// A human act or a human verification (edges A and C). Only from the founder's quoted words.
#Attestation: {
	role:        #Role
	what:        string & !=""
	date:        #Date
	words:       #Words
	valid_until: #Date
}

attestations: [#Slug]: #Attestation

// A provider's own attestation and the shared responsibility (edge B).
#Provider: {
	name:            string & !=""
	standard:        "SOC 2 Type II" | "ISO/IEC 27001"
	certificate_url: #Url
	theirs:          string & !=""
	ours:            string & !=""
	review_by:       #Date
}

providers: [#Slug]: #Provider

// Evidence that cannot be public (edge L): its digest and who signed it.
#PrivateRecord: {
	where:       "private-monorepo" | "ci-artefact"
	sha256:      =~"^[0-9a-f]{64}$"
	signed_by:   #Role
	date:        #Date
	valid_until: #Date
}

private_records: [#Slug]: #PrivateRecord

// An exception (edge I): counted apart, never met; only from the founder's words.
#Exception: {
	item:                 string & !=""
	decision:             #Decision
	owner_role:           #Role
	reason:               string & !=""
	compensating_control: or([for k, _ in controls {k}])
	words:                #Words
	expires:              #Date
}

exceptions: [#Slug]: #Exception

// An exception of one part of a control (edge I): the part names it, and the control it belongs to is named here.
#PartException: {
	control:              or([for k, _ in controls {k}])
	decision:             #Decision
	owner_role:           #Role
	reason:               string & !=""
	compensating_control: or([for k, _ in controls {k}])
	words:                #Words
	expires:              #Date
}

part_exceptions: [#Slug]: #PartException

// A change that makes an item not applicable, removes its evidence or narrows its condition (edge
// M) is refused by `mise run compliance:check` unless a weakening names the item and the decision.
#Weakening: {
	item:     string & !=""
	what:     string & !=""
	decision: #Decision
}

weakenings: [#Slug]: #Weakening

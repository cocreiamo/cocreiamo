// The organization of compliance by traits (shared/skills/organizing-compliance-by-traits/SKILL.md).
// Obligations attach to traits, never to a kind of delivery. A thing (a client project, a product,
// an internal tool) declares its facts and its traits; what applies to it is the union of the
// obligations its traits bring, the strictest parameter winning, plus the two layers every thing
// inherits (organization, platform). A preset is only a starting set of traits. Each layer and each
// trait is an OSCAL profile: a selection of catalog items with parameters. The catalogs are the
// checklists of shared/compliance and the catalog of this folder (catalog.cue).
package obligations

#Date: =~"^[0-9]{4}-[0-9]{2}-[0-9]{2}$"

// "<catalog>/<item>": the id of a checklist of shared/compliance, or "legal" for catalog.cue.
#ItemRef: =~"^[a-z0-9.-]+/[A-Za-z0-9._-]+$"

// Who carries an obligation for a thing: the client, us, a provider, or the parts are split.
#Owner: "client" | "us" | "provider" | "shared"

// An OSCAL set-parameter. `stricter` says which way is stricter, so the union of traits keeps one value.
#Param: {
	value:    number
	unit:     string & !=""
	stricter: "lower" | "higher"
}

// One selected item of a catalog, with its parameters and the default owner for a client project.
#Select: {
	item:  #ItemRef
	owner: #Owner | *"us"
	params: [=~"^[a-z][a-z0-9_]*$"]: #Param
}

// An OSCAL profile in typed source: what it is for, in plain words, and what it selects.
#Profile: {
	title: string & !=""
	// Read by the founder before work starts: one sentence, no jargon.
	plain:   string & !=""
	selects: [...#Select]
	// The day by which a profile that selects nothing yet must select something (flagged for review).
	review_by?: #Date
}

#TraitName: =~"^[a-z][a-z0-9-]*$"

#Country:      "IT" | "EU-other" | "non-EU"
#SizeClass:    "micro" | "small" | "medium" | "large" | "public-body" | "ours"
#Sector:       "none" | "health" | "finance" | "public-sector" | "energy" | "transport" | "digital-infrastructure"
#DataCategory: "identity" | "contact" | "account" | "usage" | "payment" | "health" | "minors" | "location" | "user-content"

// The facts a thing declares. Facts derive traits (facts.cue); they never name a client.
#Facts: {
	// The countries whose people the thing serves; the law of each applies.
	countries:       [#Country, ...#Country]
	data_categories: [...#DataCategory]
	payments:        bool
	size_class:      #SizeClass
	sector:          #Sector
}

// The split of the personal-data roles and of what each party owns (the statement of applicability).
#Responsibility: {
	controller: "client" | "us" | "none"
	processor:  "us" | "none"
	// The providers that host or process for the thing, by the name of the company.
	providers:     [...string]
	client_owns:   [...string]
	we_own:        [...string]
	providers_own: [...string]
}

// A trait removed from a thing: allowed only with the decision record of the founder that removed it.
#Removal: {
	trait:    #TraitName
	decision: =~"^[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-z0-9-]+$"
}

#Thing: {
	kind: "client-project" | "product" | "internal-tool" | "own-site"
	// A preset is only where the traits start; `traits` adds, `removes` takes away with a decision.
	preset?:        string
	facts:          #Facts
	traits:         [...#TraitName]
	removes:        [...#Removal]
	responsibility: #Responsibility
	// Overrides of the default owner of an item for this thing.
	owners: [#ItemRef]: #Owner
}

// A regulation the organization watches: its sources, the profiles it feeds and the next review.
#Tracked: {
	title:   string & !=""
	sources: [...{url: =~"^https://", what: string & !=""}] & [_, ...]
	// The layers and traits whose obligations come from it.
	feeds:       [...string] & [_, ...]
	next_review: #Date
	// Verified at the source on a day, or not, with the reason; nothing unverified is stated as fact.
	verified: {on: #Date, note: string & !=""} | {on: "no", reason: string & !=""}
	dates:    [...{day: #Date, what: string & !=""}]
}

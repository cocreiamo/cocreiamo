// The sites the Worker of services/sites serves, and the bucket and binding each one has. A bucket
// and a binding are derived from the identifier of the site, so a name written twice cannot differ.
package facts

import "strings"

#Site: {
	id:      =~"^[a-z][a-z0-9-]*$"
	bucket:  "site-\(id)"
	binding: "SITE_" + strings.ToUpper(strings.Replace(id, "-", "_", -1))
}

// The identifiers of the sites; the one place a site is added.
_siteIds: [
	"cocreiamo-www",
	"anima-roadmap",
	// The personal site, tenant mellow-river: its bucket still carries the old name until the
	// pipeline renames it (work/2026-12-09-rename-the-bucket-of-the-personal-site-to-its-codename.md).
	"iambilotta-www",
]

sites: {for id in _siteIds {(id): #Site & {"id": id}}}

// For the TypeScript code (shared/core/src/generated/facts.ts).
let _sites = sites
typed: sites: _sites

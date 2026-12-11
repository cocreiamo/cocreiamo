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
// The preview of a pull request of a site (ADR 0002 of services/sites): a bucket of its own beside the
// live one, a binding, the name the previews answer under (pr-<number>.<host>) and the Environment that
// holds the token of that bucket alone; all but the host and the repository derive from the site.
#Preview: {
	site:        #Site
	bucket:      "\(site.bucket)-preview"
	binding:     "\(site.binding)_PREVIEW"
	host:        =~"^[a-z0-9][a-z0-9.-]*[a-z0-9]$"
	environment: "preview-\(site.id)"
	repository:  string
}

// How many days a preview lives: the lifecycle of its bucket removes it and the Worker refuses it at this age.
previewDays: 14

// The sites whose pull requests get a preview; the one place one is added.
_previewIds: {
	"cocreiamo-www": {host: "preview.cocreiamo.com", repository: "cocreiamo"}
}

previews: {for id, p in _previewIds {(id): #Preview & {site: sites[id], host: p.host, repository: p.repository}}}

// The Environment of each preview, entered by the main branch alone, holds the bucket's name and the
// credentials of its token, under the names a site publishes with.
for _, p in previews {
	environments: (p.environment): {
		repository: p.repository
		secrets:    secretSets.sitePublish
		variables:  ["SITE_BUCKET"]
	}
}

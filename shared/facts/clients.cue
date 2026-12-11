// The clients and tenants of the organization by codename, never by real name (the repository is
// public). The private monorepo holds the same registry with the folder each client lives in.
package facts

#Codename: =~"^[a-z]+-[a-z]+$"

_codenames: [
	// The personal site of the founder (decision 2026-12-09, the personal site is a tenant).
	"mellow-river",
]

clients: {for c in _codenames {(c): {codename: #Codename & c}}}

// For the TypeScript code (shared/core/src/generated/facts.ts).
let _clients = clients
typed: clients: _clients

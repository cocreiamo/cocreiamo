// The components of the organization (OSCAL component definitions), the detectors that read the tree,
// and the facts only the founder can answer. A control applies to a component by naming it in its
// condition: adding an instance here, or in the facts it is observed from, brings its controls.
package compliance

components: {
	organization: {
		title: "The organization: a one-person software house and its duties"
		scope: "organization"
		observed_by: facts: "organization"
	}
	"public-monorepo": {
		title: "The public monorepo"
		scope: "public-monorepo"
		observed_by: repository: "cocreiamo"
	}
	"private-monorepo": {
		title: "The private monorepo"
		scope: "private-monorepo"
		observed_by: repository: "cocreiamo-private"
	}
	"client-site": {
		title: "A site delivered to a client, by codename"
		scope: "client-sites"
		observed_by: facts: "clients"
	}
	product: {
		title: "A product the organization places on the market"
		scope: "products"
		observed_by: files: ["anima/AGENTS.md"]
	}
	site: {
		title: "A static site served by the sites Worker"
		scope: "public-monorepo"
		observed_by: facts: "sites"
	}
	worker: {
		title: "A Cloudflare Worker of ours"
		scope: "public-monorepo"
		observed_by: files: ["services/*/wrangler.jsonc", "services/*/wrangler.toml"]
	}
	workflow: {
		title: "A GitHub Actions workflow"
		scope: "public-monorepo"
		observed_by: files: [".github/workflows/*.yml"]
	}
	"container-image": {
		title: "A container image we build"
		scope: "public-monorepo"
		observed_by: files: ["**/Containerfile", "**/Dockerfile"]
	}
	"github-secret": {
		title: "A secret held in a GitHub Environment"
		scope: "public-monorepo"
		observed_by: facts: "environment-secrets"
	}
	"sops-file": {
		title: "A file encrypted with sops"
		scope: "public-monorepo"
		observed_by: files: ["**/*.enc.yaml"]
	}
	database: {
		title: "A database schema of ours"
		scope: "public-monorepo"
		observed_by: files: ["services/*/migrations/*.sql"]
	}
	"in-house-command": {
		title: "A typed command or Worker built in-house"
		scope: "public-monorepo"
		observed_by: facts: "in-house"
	}
	release: {
		title: "A released artefact"
		scope: "public-monorepo"
		observed_by: files: ["releases/routes/**"]
	}
}

detectors: {
	"java-code": {
		title: "Java source or a JNDI lookup"
		files: ["**/*.java", "**/pom.xml", "**/build.gradle"]
	}
	memcache: {
		title:   "A memcache client"
		files:   ["**/package.json"]
		pattern: "\"(memcached|memjs)\""
	}
	"mail-sender": {
		title:   "Code that sends mail"
		files:   ["services/*/src/**/*.ts"]
		pattern: "(nodemailer|send_email|SendEmail|smtp)"
	}
	"mtls-client-auth": {
		title:   "A service that authenticates a client by certificate"
		files:   ["services/*/src/**/*.ts", "infrastructure/**/*.tf"]
		pattern: "(mtls_certificate|tls_client_auth|clientCertificate)"
	}
	"file-upload": {
		title:   "A request handler that accepts files"
		files:   ["services/*/src/**/*.ts"]
		pattern: "(multipart/form-data|formData\\(\\))"
	}
	webrtc: {
		title:   "A TURN, WebRTC or DTLS endpoint"
		files:   ["services/*/src/**/*.ts", "**/package.json"]
		pattern: "(RTCPeerConnection|\"(coturn|node-turn|werift)\")"
	}
	"payment-sdk": {
		title:   "A payment SDK in a dependency list"
		files:   ["**/package.json", "**/composer.json"]
		pattern: "\"(stripe|@stripe/[a-z-]+|@paypal/[a-z-]+|braintree|mollie|@mollie/[a-z-]+)\""
	}
	"personal-data-field": {
		title:   "A field of a database schema that holds personal data"
		files:   ["services/*/migrations/*.sql"]
		pattern: "\\b(?i:email|phone|birth|address|surname|first_name|last_name|tax_code|fiscal_code)\\b"
	}
	graphql: {
		title:   "A GraphQL server or schema"
		files:   ["**/package.json", "services/*/src/**/*.ts"]
		pattern: "(\"graphql\"|\"@apollo/server\"|graphql-yoga|buildSchema\\()"
	}
	websocket: {
		title:   "A handler that accepts WebSocket connections"
		files:   ["services/*/src/**/*.ts"]
		pattern: "(WebSocketPair|acceptWebSocket|\\.accept\\(\\))"
	}
	"oauth-or-oidc": {
		title:   "Code acting as an OAuth client, resource server or OpenID provider, or signing users in through another identity provider"
		files:   ["services/*/src/**/*.ts", "**/package.json"]
		pattern: "(\"(openid-client|oauth4webapi|@auth/core|passport)\"|authorization_code|/oauth2?/|\\.well-known/openid-configuration)"
	}
	"self-contained-tokens": {
		title:   "Code that issues or accepts self-contained tokens (JWT and the like)"
		files:   ["services/*/src/**/*.ts", "**/package.json"]
		pattern: "(\"(jose|jsonwebtoken|@tsndr/cloudflare-worker-jwt)\"|jwtVerify|SignJWT)"
	}
	"cookie-set": {
		title:   "Code that sets a cookie"
		files:   ["services/*/src/**/*.ts", "www/**/*.ts", "www/**/*.html"]
		pattern: "(Set-Cookie|document\\.cookie)"
	}
	"wordpress-theme": {
		title: "A WordPress theme in the public tree"
		files: ["**/wp-content/themes/*/style.css", "**/wp-content/themes/*/theme.json"]
	}
}

facts: {
	"processes-minors-data": {
		state:           "answered"
		value:           false
		decision:        "architecture/decisions/2026-12-10-the-ten-facts-of-the-organization-are-answered.md"
		review_by:       "2027-06-10"
		question:        "Does any product or client site of the organization knowingly process personal data of minors?"
		contradicted_by: []
	}
	"takes-payments": {
		state:           "answered"
		value:           false
		decision:        "architecture/decisions/2026-12-10-the-ten-facts-of-the-organization-are-answered.md"
		review_by:       "2027-06-10"
		question:        "Does the organization, a product or a client site take payments online?"
		contradicted_by: ["payment-sdk"]
	}
	"processes-personal-data": {
		state:           "answered"
		value:           true
		decision:        "architecture/decisions/2026-12-10-the-ten-facts-of-the-organization-are-answered.md"
		review_by:       "2027-06-10"
		question:        "Does a product or a client site of ours process personal data beyond the operator's own logs?"
		contradicted_by: ["personal-data-field"]
	}
	"is-dns-or-registrar-reseller": {
		// Reopened before review_by when the organization starts reselling DNS or domains (decision below).
		state:           "answered"
		value:           false
		decision:        "architecture/decisions/2026-12-10-the-ten-facts-of-the-organization-are-answered.md"
		review_by:       "2027-06-10"
		question:        "Does the organization provide DNS service or resell domain registrations to others?"
		contradicted_by: []
	}
	"is-essential-or-important-entity": {
		state:           "answered"
		value:           false
		decision:        "architecture/decisions/2026-12-10-the-ten-facts-of-the-organization-are-answered.md"
		review_by:       "2027-06-10"
		question:        "Is the organization an essential or important entity under NIS2 (by size or by sector)?"
		contradicted_by: []
	}
	"places-products-on-the-eu-market": {
		// Becomes true at the first release of anima or rogita (decision below).
		state:           "answered"
		value:           false
		decision:        "architecture/decisions/2026-12-10-the-ten-facts-of-the-organization-are-answered.md"
		review_by:       "2027-06-10"
		question:        "Does the organization place a product with digital elements on the EU market (Cyber Resilience Act)?"
		contradicted_by: []
	}
	"receives-mail-on-own-domain": {
		state:           "answered"
		value:           true
		decision:        "architecture/decisions/2026-12-10-the-ten-facts-of-the-organization-are-answered.md"
		review_by:       "2027-06-10"
		question:        "Does the organization receive mail on its own domains?"
		contradicted_by: []
	}
	"is-a-microenterprise-under-the-eaa": {
		state:           "answered"
		value:           true
		decision:        "architecture/decisions/2026-12-10-the-ten-facts-of-the-organization-are-answered.md"
		review_by:       "2027-06-10"
		question:        "Is the organization a microenterprise that the European Accessibility Act exempts for services?"
		contradicted_by: []
	}
	"runs-wordpress": {
		// The client sites in the private monorepo are WordPress; the public check cannot read them (decision below).
		state:           "answered"
		value:           true
		decision:        "architecture/decisions/2026-12-10-the-ten-facts-of-the-organization-are-answered.md"
		review_by:       "2027-06-10"
		question:        "Does any client site run WordPress?"
		contradicted_by: ["wordpress-theme"]
	}
	"has-staff": {
		state:           "answered"
		value:           false
		decision:        "architecture/decisions/2026-12-10-client-sites-never-count-against-the-organization.md"
		review_by:       "2027-12-10"
		question:        "Does the organization have staff or contractors other than the founder?"
		contradicted_by: []
	}
}

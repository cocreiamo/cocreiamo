// The catalog OWASP Application Security Verification Standard: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"owasp-asvs": {
		"name":    "OWASP Application Security Verification Standard"
		"version": "5.0.0 (2025-05)"
		"read":    "2026-12-09"
		"items": {
			"V1.1.1": {
				"title":   "Input is decoded to canonical form once, before any processing"
				"level":   "level-2"
				"control": "output-is-encoded-for-its-context-and-input-is-decoded-once"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.1.2": {
				"title":   "Output is encoded at the last step before the interpreter"
				"level":   "level-2"
				"control": "output-is-encoded-for-its-context-and-input-is-decoded-once"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.2.1": {
				"title":   "Output encoding fits the context of HTTP, HTML and XML responses"
				"level":   "level-1"
				"control": "output-is-encoded-for-its-context-and-input-is-decoded-once"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.2.2": {
				"title":   "Untrusted data in built URLs is encoded for its context"
				"level":   "level-1"
				"control": "output-is-encoded-for-its-context-and-input-is-decoded-once"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.2.3": {
				"title":   "Dynamic JavaScript and JSON content is escaped"
				"level":   "level-1"
				"control": "output-is-encoded-for-its-context-and-input-is-decoded-once"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.2.4": {
				"title":   "Database queries are parameterised or otherwise injection-safe"
				"level":   "level-1"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.2.5": {
				"title":   "OS command injection is prevented"
				"level":   "level-1"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.2.6": {
				"title":   "LDAP injection is prevented"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.2.7": {
				"title":   "XPath injection is prevented"
				"level":   "level-2"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.2.8": {
				"title":   "LaTeX processors are configured safely"
				"level":   "level-2"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.2.9": {
				"title":   "Special characters in regular expressions are escaped"
				"level":   "level-2"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"component": "worker"
				}
			}
			"V1.2.10": {
				"title":   "CSV and formula injection is prevented"
				"level":   "level-3"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.3.1": {
				"title":   "Untrusted HTML from rich editors is sanitised by a trusted library"
				"level":   "level-1"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.3.2": {
				"title":   "No dynamic code execution such as eval on untrusted data"
				"level":   "level-1"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"any": [
						{
							"component": "private-monorepo"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.3.3": {
				"title":   "Data is sanitised before entering a dangerous context"
				"level":   "level-2"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.3.4": {
				"title":   "Scriptable SVG content is validated or sanitised"
				"level":   "level-2"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.3.5": {
				"title":   "Scriptable template and markup languages from users are sanitised or disabled"
				"level":   "level-2"
				"control": "output-is-encoded-for-its-context-and-input-is-decoded-once"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.3.6": {
				"title":   "Server-side request forgery is prevented by allowlists"
				"level":   "level-2"
				"control": "outbound-calls-and-redirects-reach-only-allowlisted-destinations"
				"narrows": {
					"component": "worker"
				}
			}
			"V1.3.7": {
				"title":   "Templates are never built from untrusted input"
				"level":   "level-2"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.3.8": {
				"title":   "Input to JNDI queries is sanitised"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"detected": "java-code"
				}
			}
			"V1.3.9": {
				"title":   "Content sent to memcache is sanitised"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"detected": "memcache"
				}
			}
			"V1.3.10": {
				"title":   "Untrusted format strings are sanitised"
				"level":   "level-2"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"component": "worker"
				}
			}
			"V1.3.11": {
				"title":   "Input to mail systems is sanitised against SMTP and IMAP injection"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"detected": "mail-sender"
				}
			}
			"V1.3.12": {
				"title":   "Regular expressions are free from catastrophic backtracking"
				"level":   "level-3"
				"control": "code-linted"
				"narrows": {
					"component": "worker"
				}
			}
			"V1.4.1": {
				"title":   "Memory-safe string and copy operations prevent overflows"
				"level":   "level-2"
				"control": "product-code-is-memory-safe-or-has-a-recorded-exception"
			}
			"V1.4.2": {
				"title":   "Integer overflows are prevented by range and sign checks"
				"level":   "level-2"
				"control": "every-input-of-a-service-is-validated-against-its-declared-allowlist-schema"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.4.3": {
				"title":   "Freed memory is released and pointers cleared"
				"level":   "level-2"
				"control": "parsers-are-fuzzed-on-change-and-weekly"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.5.1": {
				"title":   "XML parsers are restrictive and do not resolve external entities"
				"level":   "level-1"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.5.2": {
				"title":   "Deserialisation of untrusted data is restricted"
				"level":   "level-2"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V1.5.3": {
				"title":   "Parsers of one data type behave consistently across the application"
				"level":   "level-3"
				"control": "untrusted-input-reaches-an-interpreter-only-as-bound-data"
				"narrows": {
					"component": "product"
				}
			}
			"V2.1.1": {
				"title":   "Documentation defines the input validation rules"
				"level":   "level-1"
				"control": "every-input-of-a-service-is-validated-against-its-declared-allowlist-schema"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V2.1.2": {
				"title":   "Documentation defines validation of combined data items"
				"level":   "level-2"
				"control": "every-input-of-a-service-is-validated-against-its-declared-allowlist-schema"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V2.1.3": {
				"title":   "Documentation defines business logic limits"
				"level":   "level-2"
				"control": "every-service-documents-and-enforces-its-business-limits"
			}
			"V2.2.1": {
				"title":   "Input is validated against an allowlist or expected structure"
				"level":   "level-1"
				"control": "every-input-of-a-service-is-validated-against-its-declared-allowlist-schema"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V2.2.2": {
				"title":   "Input validation is enforced on a trusted service layer"
				"level":   "level-1"
				"control": "every-input-of-a-service-is-validated-against-its-declared-allowlist-schema"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V2.2.3": {
				"title":   "Combinations of related data items are checked for sense"
				"level":   "level-2"
				"control": "every-input-of-a-service-is-validated-against-its-declared-allowlist-schema"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V2.3.1": {
				"title":   "Business flows run in the expected step order"
				"level":   "level-1"
				"control": "a-multi-step-flow-is-enforced-in-order-and-at-human-speed-on-the-server"
			}
			"V2.3.2": {
				"title":   "Business logic limits are enforced as documented"
				"level":   "level-2"
				"control": "every-service-documents-and-enforces-its-business-limits"
			}
			"V2.3.3": {
				"title":   "Business operations are transactional"
				"level":   "level-2"
				"control": "stored-data-changes-are-atomic-and-resources-cannot-be-double-booked"
			}
			"V2.3.4": {
				"title":   "Scarce resources are locked against double booking"
				"level":   "level-2"
				"control": "stored-data-changes-are-atomic-and-resources-cannot-be-double-booked"
			}
			"V2.3.5": {
				"title":   "High-value flows need approval from more than one person"
				"level":   "level-3"
				"control": "a-high-value-flow-of-a-product-needs-approval-of-a-second-person"
			}
			"V2.4.1": {
				"title":   "Anti-automation limits calls to application functions"
				"level":   "level-2"
				"control": "every-public-dynamic-endpoint-has-a-request-rate-limit"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V2.4.2": {
				"title":   "Flows require realistic human timing"
				"level":   "level-3"
				"control": "a-multi-step-flow-is-enforced-in-order-and-at-human-speed-on-the-server"
				"narrows": {
					"component": "product"
				}
			}
			"V3.1.1": {
				"title":   "Documentation states the browser security features the application needs"
				"level":   "level-3"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.2.1": {
				"title":   "Browsers cannot render a response in the wrong context"
				"level":   "level-1"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.2.2": {
				"title":   "Text is shown with safe rendering functions, not as HTML"
				"level":   "level-1"
				"control": "output-is-encoded-for-its-context-and-input-is-decoded-once"
			}
			"V3.2.3": {
				"title":   "DOM clobbering is avoided"
				"level":   "level-3"
				"control": "output-is-encoded-for-its-context-and-input-is-decoded-once"
			}
			"V3.3.1": {
				"title":   "Cookies carry the Secure attribute and a Secure or Host prefix"
				"level":   "level-1"
				"control": "a-cookie-a-site-sets-carries-the-agreed-attributes-or-none-is-set"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.3.2": {
				"title":   "Cookie SameSite is set according to the cookie's purpose"
				"level":   "level-2"
				"control": "a-cookie-a-site-sets-carries-the-agreed-attributes-or-none-is-set"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.3.3": {
				"title":   "Cookies use the Host prefix unless meant to be shared"
				"level":   "level-2"
				"control": "a-cookie-a-site-sets-carries-the-agreed-attributes-or-none-is-set"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.3.4": {
				"title":   "Cookies hidden from scripts carry HttpOnly"
				"level":   "level-2"
				"control": "a-cookie-a-site-sets-carries-the-agreed-attributes-or-none-is-set"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.3.5": {
				"title":   "Cookies stay under 4096 bytes"
				"level":   "level-3"
				"control": "a-cookie-a-site-sets-carries-the-agreed-attributes-or-none-is-set"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.4.1": {
				"title":   "Every response carries Strict-Transport-Security"
				"level":   "level-1"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.4.2": {
				"title":   "The CORS allowed origin is fixed or checked against an allowlist"
				"level":   "level-1"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.4.3": {
				"title":   "Responses carry a Content-Security-Policy"
				"level":   "level-2"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.4.4": {
				"title":   "Responses carry X-Content-Type-Options nosniff"
				"level":   "level-2"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.4.5": {
				"title":   "A referrer policy prevents leaking sensitive data"
				"level":   "level-2"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.4.6": {
				"title":   "frame-ancestors stops unwanted embedding"
				"level":   "level-2"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.4.7": {
				"title":   "The Content-Security-Policy names a violation report location"
				"level":   "level-3"
				"control": "csp-violations-are-reported-to-an-eu-endpoint"
			}
			"V3.4.8": {
				"title":   "Document responses carry Cross-Origin-Opener-Policy"
				"level":   "level-3"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.5.1": {
				"title":   "Cross-origin requests to sensitive functions are blocked without preflight reliance"
				"level":   "level-1"
				"control": "every-request-is-authorised-on-the-server-and-refused-by-default"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.5.2": {
				"title":   "Preflight-reliant functions cannot be reached by simple cross-origin requests"
				"level":   "level-1"
				"control": "every-request-is-authorised-on-the-server-and-refused-by-default"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.5.3": {
				"title":   "Sensitive functions use POST, PUT, PATCH or DELETE, never GET"
				"level":   "level-1"
				"control": "every-request-is-authorised-on-the-server-and-refused-by-default"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.5.4": {
				"title":   "Separate applications use separate hostnames"
				"level":   "level-2"
				"control": "every-application-has-its-own-hostname"
			}
			"V3.5.5": {
				"title":   "postMessage input from untrusted origins is discarded"
				"level":   "level-2"
				"control": "browser-message-handlers-validate-origin-and-shape"
			}
			"V3.5.6": {
				"title":   "JSONP is not enabled"
				"level":   "level-3"
				"control": "client-side-assets-are-self-hosted-or-integrity-checked-and-sensitive-data-reaches-only"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.5.7": {
				"title":   "Authorised data is not placed in script resources"
				"level":   "level-3"
				"control": "scripts-never-carry-authorised-data"
			}
			"V3.5.8": {
				"title":   "Authenticated resources load or embed only when intended"
				"level":   "level-3"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.6.1": {
				"title":   "External client-side assets are integrity-checked or self-hosted"
				"level":   "level-3"
				"control": "client-side-assets-are-self-hosted-or-integrity-checked-and-sensitive-data-reaches-only"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.7.1": {
				"title":   "Only supported and secure client technologies are used"
				"level":   "level-2"
				"control": "sites-use-only-supported-client-technology-and-document-unsupported-browser-behaviour"
			}
			"V3.7.2": {
				"title":   "Automatic redirects go only to allowlisted destinations"
				"level":   "level-2"
				"control": "outbound-calls-and-redirects-reach-only-allowlisted-destinations"
			}
			"V3.7.3": {
				"title":   "The user is warned before leaving to an outside URL"
				"level":   "level-3"
				"control": "outbound-calls-and-redirects-reach-only-allowlisted-destinations"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V3.7.4": {
				"title":   "The domain is on the HSTS preload list"
				"level":   "level-3"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V3.7.5": {
				"title":   "Unsupported browsers are handled as documented"
				"level":   "level-3"
				"control": "sites-use-only-supported-client-technology-and-document-unsupported-browser-behaviour"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V4.1.1": {
				"title":   "Responses with a body carry a correct Content-Type and charset"
				"level":   "level-1"
				"control": "every-file-has-type-and-cache-rule"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V4.1.2": {
				"title":   "Only user-facing endpoints redirect from HTTP to HTTPS"
				"level":   "level-2"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V4.1.3": {
				"title":   "Headers set by intermediaries cannot be overridden by the end user"
				"level":   "level-2"
				"control": "no-service-trusts-a-client-settable-header"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V4.1.4": {
				"title":   "Only explicitly supported HTTP methods are allowed"
				"level":   "level-3"
				"control": "only-reading-methods-answered"
			}
			"V4.1.5": {
				"title":   "Highly sensitive requests carry per-message signatures"
				"level":   "level-3"
				"control": "sensitive-requests-carry-per-message-signatures"
			}
			"V4.2.1": {
				"title":   "All components agree on HTTP message boundaries"
				"level":   "level-2"
				"control": "http-message-framing-is-never-built-by-hand"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V4.2.2": {
				"title":   "Content-Length never conflicts with message framing"
				"level":   "level-3"
				"control": "http-message-framing-is-never-built-by-hand"
			}
			"V4.2.3": {
				"title":   "HTTP/2 and HTTP/3 messages carry no connection-specific headers"
				"level":   "level-3"
				"control": "http-message-framing-is-never-built-by-hand"
			}
			"V4.2.4": {
				"title":   "HTTP/2 and HTTP/3 headers contain no line breaks"
				"level":   "level-3"
				"control": "http-message-framing-is-never-built-by-hand"
			}
			"V4.2.5": {
				"title":   "Outgoing requests avoid overly long or malformed URIs and headers"
				"level":   "level-3"
				"control": "every-outbound-call-has-a-timeout-bounded-retries-and-length-limits"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V4.3.1": {
				"title":   "GraphQL queries are limited against denial of service"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "graphql"
						},
					]
				}
			}
			"V4.3.2": {
				"title":   "GraphQL introspection is off in production"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "graphql"
						},
					]
				}
			}
			"V4.4.1": {
				"title":   "WebSocket connections use TLS"
				"level":   "level-1"
				"control": "every-connection-is-encrypted-with-no-plaintext-fallback"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "product"
								},
								{
									"component": "worker"
								},
							]
						},
						{
							"detected": "websocket"
						},
					]
				}
			}
			"V4.4.2": {
				"title":   "The WebSocket handshake checks the Origin header"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "websocket"
						},
					]
				}
			}
			"V4.4.3": {
				"title":   "WebSockets use dedicated session tokens where normal sessions do not fit"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "websocket"
						},
					]
				}
			}
			"V4.4.4": {
				"title":   "WebSocket tokens are issued through the authenticated HTTPS session"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "websocket"
						},
					]
				}
			}
			"V5.1.1": {
				"title":   "Documentation defines permitted file types, extensions and sizes"
				"level":   "level-2"
				"control": "an-upload-feature-declares-and-enforces-type-size-archive-limits-and-scanning"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "product"
								},
							]
						},
						{
							"detected": "file-upload"
						},
					]
				}
			}
			"V5.2.1": {
				"title":   "Only files of a size the application can process are accepted"
				"level":   "level-1"
				"control": "an-upload-feature-declares-and-enforces-type-size-archive-limits-and-scanning"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "product"
								},
							]
						},
						{
							"detected": "file-upload"
						},
					]
				}
			}
			"V5.2.2": {
				"title":   "File extension and content must match an expected type"
				"level":   "level-1"
				"control": "an-upload-feature-declares-and-enforces-type-size-archive-limits-and-scanning"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "product"
								},
							]
						},
						{
							"detected": "file-upload"
						},
					]
				}
			}
			"V5.2.3": {
				"title":   "Compressed files are checked for unpacked size and count"
				"level":   "level-2"
				"control": "an-upload-feature-declares-and-enforces-type-size-archive-limits-and-scanning"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "file-upload"
						},
					]
				}
			}
			"V5.2.4": {
				"title":   "A per-user file size and count quota is enforced"
				"level":   "level-3"
				"control": "an-upload-feature-declares-and-enforces-type-size-archive-limits-and-scanning"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "file-upload"
						},
					]
				}
			}
			"V5.2.5": {
				"title":   "Archives with symbolic links are rejected"
				"level":   "level-3"
				"control": "an-upload-feature-declares-and-enforces-type-size-archive-limits-and-scanning"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "file-upload"
						},
					]
				}
			}
			"V5.2.6": {
				"title":   "Images over the pixel limit are rejected"
				"level":   "level-3"
				"control": "an-upload-feature-declares-and-enforces-type-size-archive-limits-and-scanning"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "file-upload"
						},
					]
				}
			}
			"V5.3.1": {
				"title":   "Uploaded files are never executed as server code"
				"level":   "level-1"
				"control": "every-file-has-type-and-cache-rule"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "product"
								},
								{
									"component": "worker"
								},
							]
						},
						{
							"detected": "file-upload"
						},
					]
				}
			}
			"V5.3.2": {
				"title":   "File paths come from trusted data, not user filenames"
				"level":   "level-1"
				"control": "request-path-resolved-or-refused"
			}
			"V5.3.3": {
				"title":   "Server-side extraction ignores user-supplied paths"
				"level":   "level-3"
				"control": "an-upload-feature-declares-and-enforces-type-size-archive-limits-and-scanning"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "worker"
								},
							]
						},
						{
							"detected": "file-upload"
						},
					]
				}
			}
			"V5.4.1": {
				"title":   "User-submitted filenames are validated or ignored"
				"level":   "level-2"
				"control": "a-download-sets-its-own-filename-in-content-disposition"
			}
			"V5.4.2": {
				"title":   "Served file names are encoded safely"
				"level":   "level-2"
				"control": "a-download-sets-its-own-filename-in-content-disposition"
			}
			"V5.4.3": {
				"title":   "Files from untrusted sources are scanned for malware"
				"level":   "level-2"
				"control": "an-upload-feature-declares-and-enforces-type-size-archive-limits-and-scanning"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "product"
								},
							]
						},
						{
							"detected": "file-upload"
						},
					]
				}
			}
			"V6.1.1": {
				"title":   "Documentation defines rate limiting and anti-automation for authentication"
				"level":   "level-1"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V6.1.2": {
				"title":   "A list of context-specific forbidden password words is documented"
				"level":   "level-2"
				"control": "anima-password-policy-is-declared-in-the-realm-and-tested"
			}
			"V6.1.3": {
				"title":   "All authentication pathways are documented together"
				"level":   "level-2"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"component": "product"
				}
			}
			"V6.2.1": {
				"title":   "Passwords have a minimum length of 8, 15 recommended"
				"level":   "level-1"
				"control": "anima-password-policy-is-declared-in-the-realm-and-tested"
			}
			"V6.2.2": {
				"title":   "Users can change their password"
				"level":   "level-1"
				"control": "anima-password-screens-pass-the-acceptance-tests"
			}
			"V6.2.3": {
				"title":   "Changing a password requires the current and new one"
				"level":   "level-1"
				"control": "anima-password-screens-pass-the-acceptance-tests"
			}
			"V6.2.4": {
				"title":   "Passwords are checked against the top 3000 common passwords"
				"level":   "level-1"
				"control": "anima-password-policy-is-declared-in-the-realm-and-tested"
			}
			"V6.2.5": {
				"title":   "Any character composition is allowed, no composition rules"
				"level":   "level-1"
				"control": "anima-password-policy-is-declared-in-the-realm-and-tested"
			}
			"V6.2.6": {
				"title":   "Password fields mask the entry"
				"level":   "level-1"
				"control": "anima-password-screens-pass-the-acceptance-tests"
			}
			"V6.2.7": {
				"title":   "Paste and password managers are permitted"
				"level":   "level-1"
				"control": "anima-password-screens-pass-the-acceptance-tests"
			}
			"V6.2.8": {
				"title":   "The password is verified exactly as typed"
				"level":   "level-1"
				"control": "passwords-are-never-stored-outside-the-identity-provider-and-then-only-with-a-slow"
				"narrows": {
					"component": "product"
				}
			}
			"V6.2.9": {
				"title":   "Passwords of at least 64 characters are permitted"
				"level":   "level-2"
				"control": "anima-password-policy-is-declared-in-the-realm-and-tested"
			}
			"V6.2.10": {
				"title":   "A password stays valid until compromised, no periodic rotation"
				"level":   "level-2"
				"control": "anima-password-policy-is-declared-in-the-realm-and-tested"
			}
			"V6.2.11": {
				"title":   "The context-specific word list blocks easy passwords"
				"level":   "level-2"
				"control": "anima-password-policy-is-declared-in-the-realm-and-tested"
			}
			"V6.2.12": {
				"title":   "Passwords are checked against breached password sets"
				"level":   "level-2"
				"control": "anima-password-policy-is-declared-in-the-realm-and-tested"
			}
			"V6.3.1": {
				"title":   "Credential stuffing and brute force are prevented"
				"level":   "level-1"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"component": "product"
				}
			}
			"V6.3.2": {
				"title":   "Default accounts are absent or disabled"
				"level":   "level-1"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"component": "product"
				}
			}
			"V6.3.3": {
				"title":   "Sign-in uses a second factor or a combination of single factors"
				"level":   "level-2"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V6.3.4": {
				"title":   "No undocumented authentication pathways exist"
				"level":   "level-2"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"component": "product"
				}
			}
			"V6.3.5": {
				"title":   "Users are told of suspicious sign-in attempts"
				"level":   "level-3"
				"control": "users-are-told-of-suspicious-sign-ins-and-credential-changes"
			}
			"V6.3.6": {
				"title":   "Email is not used as an authentication factor"
				"level":   "level-3"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"component": "product"
				}
			}
			"V6.3.7": {
				"title":   "Users are told when authentication details change"
				"level":   "level-3"
				"control": "users-are-told-of-suspicious-sign-ins-and-credential-changes"
			}
			"V6.3.8": {
				"title":   "Failed sign-in does not reveal whether a user exists"
				"level":   "level-3"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"component": "product"
				}
			}
			"V6.4.1": {
				"title":   "Initial passwords and activation codes are random and expire"
				"level":   "level-1"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"component": "product"
				}
			}
			"V6.4.2": {
				"title":   "No password hints or secret questions"
				"level":   "level-1"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"component": "product"
				}
			}
			"V6.4.3": {
				"title":   "Password reset is secure and keeps second factors in force"
				"level":   "level-2"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"component": "product"
				}
			}
			"V6.4.4": {
				"title":   "Losing a second factor needs identity proofing as at enrolment"
				"level":   "level-2"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V6.4.5": {
				"title":   "Renewal of expiring authenticators is sent in time"
				"level":   "level-3"
				"control": "credentials-rotate"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V6.4.6": {
				"title":   "Administrators can start a reset but not choose the password"
				"level":   "level-3"
				"control": "every-authentication-path-of-anima-is-declared-strong-and-resists-abuse"
				"narrows": {
					"component": "product"
				}
			}
			"V6.5.1": {
				"title":   "Lookup secrets and one-time codes work only once"
				"level":   "level-2"
				"control": "anima-one-time-codes-are-single-use-random-and-short-lived"
			}
			"V6.5.2": {
				"title":   "Stored low-entropy lookup secrets are hashed"
				"level":   "level-2"
				"control": "passwords-are-never-stored-outside-the-identity-provider-and-then-only-with-a-slow"
				"narrows": {
					"component": "product"
				}
			}
			"V6.5.3": {
				"title":   "Lookup secrets and seeds come from a secure random generator"
				"level":   "level-2"
				"control": "unguessable-values-come-from-a-secure-random-generator-with-128-bits"
				"narrows": {
					"component": "product"
				}
			}
			"V6.5.4": {
				"title":   "Lookup secrets and out-of-band codes have enough entropy"
				"level":   "level-2"
				"control": "anima-one-time-codes-are-single-use-random-and-short-lived"
			}
			"V6.5.5": {
				"title":   "Out-of-band requests and one-time codes have a lifetime"
				"level":   "level-2"
				"control": "one-time-codes-and-out-of-band-requests-expire-within-ten-minutes-and-totp-within-thirty"
			}
			"V6.5.6": {
				"title":   "Any authentication factor can be revoked"
				"level":   "level-3"
				"control": "a-lost-or-stolen-authentication-factor-is-revoked-the-same-day"
			}
			"V6.5.7": {
				"title":   "Biometrics are used only as a secondary factor"
				"level":   "level-3"
				"control": "biometrics-are-never-the-sole-authentication-factor"
			}
			"V6.5.8": {
				"title":   "One-time codes are checked against a trusted time source"
				"level":   "level-3"
				"control": "one-time-passwords-are-validated-against-a-trusted-server-time"
			}
			"V6.6.1": {
				"title":   "Telephone and SMS codes are restricted or avoided"
				"level":   "level-2"
				"control": "no-authentication-code-is-delivered-by-phone-or-sms"
			}
			"V6.6.2": {
				"title":   "Out-of-band codes are bound to the original request"
				"level":   "level-2"
				"control": "an-out-of-band-code-works-only-for-the-request-that-created-it"
			}
			"V6.6.3": {
				"title":   "Code-based out-of-band authentication is rate limited"
				"level":   "level-2"
				"control": "code-based-authentication-attempts-are-rate-limited"
			}
			"V6.6.4": {
				"title":   "Push-based authentication is rate limited"
				"level":   "level-3"
				"control": "push-based-authentication-is-not-used-unless-rate-limited"
			}
			"V6.7.1": {
				"title":   "Certificates verifying authentication assertions are protected"
				"level":   "level-3"
				"control": "anima-authentication-uses-a-vetted-library-and-protects-its-verification-material"
			}
			"V6.7.2": {
				"title":   "Challenge nonces are at least 64 bits and unique"
				"level":   "level-3"
				"control": "anima-authentication-uses-a-vetted-library-and-protects-its-verification-material"
			}
			"V6.8.1": {
				"title":   "One identity provider cannot spoof a user of another"
				"level":   "level-2"
				"control": "a-principal-is-identified-by-issuer-and-subject-and-a-change-of-authorisation-takes-effect"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V6.8.2": {
				"title":   "Signatures on authentication assertions are always verified"
				"level":   "level-2"
				"control": "a-token-is-trusted-only-after-signature-validity-type-and-audience-are-verified"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "organization"
								},
								{
									"component": "product"
								},
							]
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V6.8.3": {
				"title":   "SAML assertions are used once within their validity"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V6.8.4": {
				"title":   "The identity provider's authentication strength is verified"
				"level":   "level-2"
				"control": "every-administrator-signs-in-with-a-passkey-through-the-single-identity-provider-and-every"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "organization"
								},
								{
									"component": "product"
								},
							]
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V7.1.1": {
				"title":   "Session timeouts and maximum lifetime are documented"
				"level":   "level-2"
				"control": "session-lifetimes-are-documented-decided-and-match-configuration"
			}
			"V7.1.2": {
				"title":   "The number of concurrent sessions is documented"
				"level":   "level-2"
				"control": "session-lifetimes-are-documented-decided-and-match-configuration"
			}
			"V7.1.3": {
				"title":   "Federated session management is documented"
				"level":   "level-2"
				"control": "session-lifetimes-are-documented-decided-and-match-configuration"
			}
			"V7.2.1": {
				"title":   "Session tokens are verified by a trusted backend"
				"level":   "level-1"
				"control": "a-token-is-trusted-only-after-signature-validity-type-and-audience-are-verified"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V7.2.2": {
				"title":   "Session tokens are generated dynamically, not static keys"
				"level":   "level-1"
				"control": "sessions-use-dynamically-issued-tokens-only"
			}
			"V7.2.3": {
				"title":   "Reference session tokens are unique and random"
				"level":   "level-1"
				"control": "unguessable-values-come-from-a-secure-random-generator-with-128-bits"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V7.2.4": {
				"title":   "A new session token is issued at every authentication"
				"level":   "level-1"
				"control": "sessions-use-dynamically-issued-tokens-only"
			}
			"V7.3.1": {
				"title":   "An inactivity timeout enforces re-authentication"
				"level":   "level-2"
				"control": "session-lifetimes-are-documented-decided-and-match-configuration"
			}
			"V7.3.2": {
				"title":   "An absolute session lifetime enforces re-authentication"
				"level":   "level-2"
				"control": "session-lifetimes-are-documented-decided-and-match-configuration"
			}
			"V7.4.1": {
				"title":   "Ending a session makes the token unusable"
				"level":   "level-1"
				"control": "a-session-can-be-ended-by-its-user-an-administrator-or-an-account-disable"
			}
			"V7.4.2": {
				"title":   "Disabling an account ends all its sessions"
				"level":   "level-1"
				"control": "a-session-can-be-ended-by-its-user-an-administrator-or-an-account-disable"
			}
			"V7.4.3": {
				"title":   "Users can end other sessions after a credential change"
				"level":   "level-2"
				"control": "a-session-can-be-ended-by-its-user-an-administrator-or-an-account-disable"
				"narrows": {
					"component": "product"
				}
			}
			"V7.4.4": {
				"title":   "Logout is easy to reach on every authenticated page"
				"level":   "level-2"
				"control": "logout-is-visible-and-clears-authenticated-data-from-the-browser"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V7.4.5": {
				"title":   "Administrators can end sessions of any user"
				"level":   "level-2"
				"control": "a-session-can-be-ended-by-its-user-an-administrator-or-an-account-disable"
			}
			"V7.5.1": {
				"title":   "Changing sensitive account attributes needs re-authentication"
				"level":   "level-2"
				"control": "a-sensitive-action-needs-strong-and-recent-authentication"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V7.5.2": {
				"title":   "Users can see and end their active sessions"
				"level":   "level-2"
				"control": "a-session-can-be-ended-by-its-user-an-administrator-or-an-account-disable"
			}
			"V7.5.3": {
				"title":   "Highly sensitive actions need extra authentication"
				"level":   "level-3"
				"control": "a-sensitive-action-needs-strong-and-recent-authentication"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V7.6.1": {
				"title":   "Sessions between relying parties and identity providers behave as documented"
				"level":   "level-2"
				"control": "session-lifetimes-are-documented-decided-and-match-configuration"
			}
			"V7.6.2": {
				"title":   "Session creation needs consent or an explicit action"
				"level":   "level-2"
				"control": "consent-and-new-sessions-need-an-explicit-user-action"
				"narrows": {
					"component": "product"
				}
			}
			"V8.1.1": {
				"title":   "Documentation defines function and data access rules"
				"level":   "level-1"
				"control": "every-service-documents-its-authorization-rules"
			}
			"V8.1.2": {
				"title":   "Documentation defines field-level access rules"
				"level":   "level-2"
				"control": "every-service-documents-its-authorization-rules"
				"narrows": {
					"component": "product"
				}
			}
			"V8.1.3": {
				"title":   "Documentation defines the contextual attributes used in access decisions"
				"level":   "level-3"
				"control": "every-service-documents-its-authorization-rules"
			}
			"V8.1.4": {
				"title":   "Documentation defines how context enters decisions"
				"level":   "level-3"
				"control": "every-service-documents-its-authorization-rules"
			}
			"V8.2.1": {
				"title":   "Function access is restricted to explicit permissions"
				"level":   "level-1"
				"control": "every-request-is-authorised-on-the-server-and-refused-by-default"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V8.2.2": {
				"title":   "Data access is restricted to explicit permissions"
				"level":   "level-1"
				"control": "a-consumer-reaches-only-the-data-and-fields-it-holds-permission-for"
				"narrows": {
					"any": [
						{
							"component": "private-monorepo"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V8.2.3": {
				"title":   "Field access is restricted to explicit permissions"
				"level":   "level-2"
				"control": "a-consumer-reaches-only-the-data-and-fields-it-holds-permission-for"
				"narrows": {
					"component": "product"
				}
			}
			"V8.2.4": {
				"title":   "Adaptive controls use environmental and contextual attributes"
				"level":   "level-3"
				"control": "every-administrator-signs-in-with-a-passkey-through-the-single-identity-provider-and-every"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V8.3.1": {
				"title":   "Authorisation is enforced on a trusted service layer"
				"level":   "level-1"
				"control": "every-request-is-authorised-on-the-server-and-refused-by-default"
				"narrows": {
					"component": "worker"
				}
			}
			"V8.3.2": {
				"title":   "Changes to authorisation values apply immediately"
				"level":   "level-3"
				"control": "a-principal-is-identified-by-issuer-and-subject-and-a-change-of-authorisation-takes-effect"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V8.3.3": {
				"title":   "Access is based on the originating subject's permissions"
				"level":   "level-3"
				"control": "an-onward-call-carries-the-permissions-of-the-originating-subject"
			}
			"V8.4.1": {
				"title":   "Multi-tenant controls keep tenants apart"
				"level":   "level-2"
				"control": "a-consumer-reaches-only-the-data-and-fields-it-holds-permission-for"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V8.4.2": {
				"title":   "Administrative interfaces have several layers of security"
				"level":   "level-3"
				"control": "every-administrator-signs-in-with-a-passkey-through-the-single-identity-provider-and-every"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V9.1.1": {
				"title":   "Self-contained tokens are verified by signature or MAC"
				"level":   "level-1"
				"control": "a-token-is-trusted-only-after-signature-validity-type-and-audience-are-verified"
				"narrows": {
					"all": [
						{
							"component": "worker"
						},
						{
							"detected": "self-contained-tokens"
						},
					]
				}
			}
			"V9.1.2": {
				"title":   "Only allowlisted algorithms create and verify tokens"
				"level":   "level-1"
				"control": "a-token-is-trusted-only-after-signature-validity-type-and-audience-are-verified"
				"narrows": {
					"all": [
						{
							"component": "worker"
						},
						{
							"detected": "self-contained-tokens"
						},
					]
				}
			}
			"V9.1.3": {
				"title":   "Token verification keys come from trusted configured sources"
				"level":   "level-1"
				"control": "a-token-is-trusted-only-after-signature-validity-type-and-audience-are-verified"
				"narrows": {
					"all": [
						{
							"component": "worker"
						},
						{
							"detected": "self-contained-tokens"
						},
					]
				}
			}
			"V9.2.1": {
				"title":   "Token validity times are checked"
				"level":   "level-1"
				"control": "a-token-is-trusted-only-after-signature-validity-type-and-audience-are-verified"
				"narrows": {
					"all": [
						{
							"component": "worker"
						},
						{
							"detected": "self-contained-tokens"
						},
					]
				}
			}
			"V9.2.2": {
				"title":   "Tokens are checked for the right type and purpose"
				"level":   "level-2"
				"control": "a-token-is-trusted-only-after-signature-validity-type-and-audience-are-verified"
				"narrows": {
					"all": [
						{
							"component": "worker"
						},
						{
							"detected": "self-contained-tokens"
						},
					]
				}
			}
			"V9.2.3": {
				"title":   "Tokens are accepted only for their audience"
				"level":   "level-2"
				"control": "a-token-is-trusted-only-after-signature-validity-type-and-audience-are-verified"
				"narrows": {
					"all": [
						{
							"component": "worker"
						},
						{
							"detected": "self-contained-tokens"
						},
					]
				}
			}
			"V9.2.4": {
				"title":   "Issuers using one key for several audiences set an audience claim"
				"level":   "level-2"
				"control": "tokens-we-issue-name-their-audience-and-reach-only-components-that-need-them"
				"narrows": {
					"all": [
						{
							"component": "worker"
						},
						{
							"detected": "self-contained-tokens"
						},
					]
				}
			}
			"V10.1.1": {
				"title":   "Tokens go only to components that need them"
				"level":   "level-2"
				"control": "tokens-we-issue-name-their-audience-and-reach-only-components-that-need-them"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "worker"
								},
							]
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.1.2": {
				"title":   "The client accepts only values from its own authorisation flow"
				"level":   "level-2"
				"control": "an-oidc-client-validates-state-nonce-issuer-and-audience-of-every-response"
			}
			"V10.2.1": {
				"title":   "The OAuth client prevents request forgery"
				"level":   "level-2"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.2.2": {
				"title":   "The OAuth client defends against mix-up attacks"
				"level":   "level-2"
				"control": "an-oidc-client-validates-state-nonce-issuer-and-audience-of-every-response"
			}
			"V10.2.3": {
				"title":   "The OAuth client requests only needed scopes"
				"level":   "level-3"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.3.1": {
				"title":   "The resource server accepts only tokens meant for it"
				"level":   "level-2"
				"control": "a-token-is-trusted-only-after-signature-validity-type-and-audience-are-verified"
				"narrows": {
					"all": [
						{
							"component": "worker"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.3.2": {
				"title":   "The resource server enforces delegated authorisation from claims"
				"level":   "level-2"
				"control": "a-token-is-trusted-only-after-signature-validity-type-and-audience-are-verified"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "worker"
								},
							]
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.3.3": {
				"title":   "A user is identified by issuer and subject claims"
				"level":   "level-2"
				"control": "a-principal-is-identified-by-issuer-and-subject-and-a-change-of-authorisation-takes-effect"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "worker"
								},
							]
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.3.4": {
				"title":   "The resource server verifies authentication strength"
				"level":   "level-2"
				"control": "a-sensitive-action-needs-strong-and-recent-authentication"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "organization"
								},
								{
									"component": "product"
								},
							]
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.3.5": {
				"title":   "Stolen access tokens cannot be replayed"
				"level":   "level-3"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "product"
								},
								{
									"component": "worker"
								},
							]
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.4.1": {
				"title":   "Redirect URIs are matched exactly against a registered list"
				"level":   "level-1"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.4.2": {
				"title":   "An authorisation code can be used once"
				"level":   "level-1"
				"control": "anima-authorization-server-expires-and-revokes-codes-and-tokens"
			}
			"V10.4.3": {
				"title":   "Authorisation codes are short-lived"
				"level":   "level-1"
				"control": "anima-authorization-server-expires-and-revokes-codes-and-tokens"
			}
			"V10.4.4": {
				"title":   "Each client may use only the grants it needs"
				"level":   "level-1"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.4.5": {
				"title":   "Refresh token replay is mitigated for public clients"
				"level":   "level-1"
				"control": "anima-authorization-server-expires-and-revokes-codes-and-tokens"
			}
			"V10.4.6": {
				"title":   "Code interception is mitigated with PKCE"
				"level":   "level-2"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.4.7": {
				"title":   "Unauthenticated client registration is restricted"
				"level":   "level-2"
				"control": "anima-authorization-server-expires-and-revokes-codes-and-tokens"
			}
			"V10.4.8": {
				"title":   "Refresh tokens have an absolute expiry"
				"level":   "level-2"
				"control": "anima-authorization-server-expires-and-revokes-codes-and-tokens"
			}
			"V10.4.9": {
				"title":   "Users can revoke refresh and reference tokens"
				"level":   "level-2"
				"control": "anima-authorization-server-expires-and-revokes-codes-and-tokens"
			}
			"V10.4.10": {
				"title":   "Confidential clients authenticate on backchannel requests"
				"level":   "level-2"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.4.11": {
				"title":   "Clients get only the scopes they need"
				"level":   "level-2"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.4.12": {
				"title":   "Each client may use only the response mode it needs"
				"level":   "level-3"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.4.13": {
				"title":   "The code grant is used with pushed authorisation requests"
				"level":   "level-3"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.4.14": {
				"title":   "Only sender-constrained access tokens are issued"
				"level":   "level-3"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.4.15": {
				"title":   "Server-side clients get authorisation details from the server"
				"level":   "level-3"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.4.16": {
				"title":   "Confidential clients use strong client authentication"
				"level":   "level-3"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.5.1": {
				"title":   "ID Token replay is mitigated"
				"level":   "level-2"
				"control": "an-oidc-client-validates-state-nonce-issuer-and-audience-of-every-response"
			}
			"V10.5.2": {
				"title":   "The client identifies users from an immutable claim"
				"level":   "level-2"
				"control": "a-principal-is-identified-by-issuer-and-subject-and-a-change-of-authorisation-takes-effect"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.5.3": {
				"title":   "A malicious authorisation server cannot impersonate another"
				"level":   "level-2"
				"control": "an-oidc-client-validates-state-nonce-issuer-and-audience-of-every-response"
			}
			"V10.5.4": {
				"title":   "The client checks the ID Token audience"
				"level":   "level-2"
				"control": "an-oidc-client-validates-state-nonce-issuer-and-audience-of-every-response"
			}
			"V10.5.5": {
				"title":   "Back-channel logout cannot force a logout or confuse tokens"
				"level":   "level-2"
				"control": "an-oidc-client-validates-state-nonce-issuer-and-audience-of-every-response"
			}
			"V10.6.1": {
				"title":   "The OpenID Provider allows only safe response modes"
				"level":   "level-2"
				"control": "anima-oauth-clients-are-declared-with-exact-uris-safe-grants-pkce-and-sender-constrained"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.6.2": {
				"title":   "The OpenID Provider mitigates forced-logout denial of service"
				"level":   "level-2"
				"control": "an-oidc-client-validates-state-nonce-issuer-and-audience-of-every-response"
			}
			"V10.7.1": {
				"title":   "Each authorisation request needs the user's consent"
				"level":   "level-2"
				"control": "consent-and-new-sessions-need-an-explicit-user-action"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.7.2": {
				"title":   "The consent screen gives clear information"
				"level":   "level-2"
				"control": "consent-and-new-sessions-need-an-explicit-user-action"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V10.7.3": {
				"title":   "Users can review, change and revoke consents"
				"level":   "level-2"
				"control": "consent-and-new-sessions-need-an-explicit-user-action"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "oauth-or-oidc"
						},
					]
				}
			}
			"V11.1.1": {
				"title":   "A key management policy and key life cycle are documented"
				"level":   "level-2"
				"control": "keys-live-in-a-managed-key-service-with-a-documented-life-cycle"
				"narrows": {
					"component": "worker"
				}
			}
			"V11.1.2": {
				"title":   "A cryptographic inventory is kept up to date"
				"level":   "level-2"
				"control": "a-cryptographic-inventory-is-generated-checked-and-algorithms-are-replaceable"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.1.3": {
				"title":   "Cryptographic discovery finds every use of cryptography"
				"level":   "level-3"
				"control": "a-cryptographic-inventory-is-generated-checked-and-algorithms-are-replaceable"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.1.4": {
				"title":   "A migration plan to post-quantum cryptography is kept"
				"level":   "level-3"
				"control": "a-cryptographic-inventory-is-generated-checked-and-algorithms-are-replaceable"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.2.1": {
				"title":   "Validated cryptographic implementations are used"
				"level":   "level-2"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.2.2": {
				"title":   "Cryptographic algorithms can be replaced (crypto agility)"
				"level":   "level-2"
				"control": "a-cryptographic-inventory-is-generated-checked-and-algorithms-are-replaceable"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.2.3": {
				"title":   "Primitives give at least 128 bits of security"
				"level":   "level-2"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.2.4": {
				"title":   "Cryptographic operations run in constant time"
				"level":   "level-3"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.2.5": {
				"title":   "Cryptographic modules fail securely"
				"level":   "level-3"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.3.1": {
				"title":   "Insecure block modes and weak padding are not used"
				"level":   "level-1"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.3.2": {
				"title":   "Only approved ciphers and modes such as AES-GCM are used"
				"level":   "level-1"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.3.3": {
				"title":   "Encrypted data is protected against modification"
				"level":   "level-2"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.3.4": {
				"title":   "A nonce is never reused with the same key"
				"level":   "level-3"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.3.5": {
				"title":   "Encryption with a separate MAC is encrypt-then-MAC"
				"level":   "level-3"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.4.1": {
				"title":   "Only approved hash functions are used"
				"level":   "level-1"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"any": [
						{
							"component": "private-monorepo"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.4.2": {
				"title":   "Passwords are stored with a slow approved password hash"
				"level":   "level-2"
				"control": "passwords-are-never-stored-outside-the-identity-provider-and-then-only-with-a-slow"
				"narrows": {
					"component": "product"
				}
			}
			"V11.4.3": {
				"title":   "Hashes in signatures and integrity checks are collision resistant"
				"level":   "level-2"
				"control": "only-published-vetted-cryptographic-algorithms-and-libraries-are-used"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.4.4": {
				"title":   "Keys derived from passwords use approved key derivation"
				"level":   "level-2"
				"control": "passwords-are-never-stored-outside-the-identity-provider-and-then-only-with-a-slow"
				"narrows": {
					"component": "product"
				}
			}
			"V11.5.1": {
				"title":   "Unguessable values come from a secure random generator"
				"level":   "level-2"
				"control": "unguessable-values-come-from-a-secure-random-generator-with-128-bits"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.5.2": {
				"title":   "The random generator is safe under heavy demand"
				"level":   "level-3"
				"control": "unguessable-values-come-from-a-secure-random-generator-with-128-bits"
				"narrows": {
					"component": "product"
				}
			}
			"V11.6.1": {
				"title":   "Only approved algorithms generate keys and signatures"
				"level":   "level-2"
				"control": "keys-live-in-a-managed-key-service-with-a-documented-life-cycle"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V11.6.2": {
				"title":   "Key exchange uses approved algorithms"
				"level":   "level-3"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "organization"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V11.7.1": {
				"title":   "Sensitive data is protected in memory while in use"
				"level":   "level-3"
				"control": "no-unmanaged-compute-or-network-resource-exists"
				"narrows": {
					"component": "product"
				}
			}
			"V11.7.2": {
				"title":   "Data minimisation limits exposure during processing"
				"level":   "level-3"
				"control": "every-processing-of-personal-data-has-a-record-a-basis-and-a-dpa"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "product"
						},
					]
				}
			}
			"V12.1.1": {
				"title":   "Only recent TLS versions are enabled"
				"level":   "level-1"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V12.1.2": {
				"title":   "Only recommended cipher suites are enabled"
				"level":   "level-2"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V12.1.3": {
				"title":   "Client certificates are verified before their identity is used"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"detected": "mtls-client-auth"
				}
			}
			"V12.1.4": {
				"title":   "Certificate revocation such as OCSP stapling is enabled"
				"level":   "level-3"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V12.1.5": {
				"title":   "Encrypted Client Hello is enabled"
				"level":   "level-3"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V12.2.1": {
				"title":   "TLS covers all external HTTP connectivity, with no fallback"
				"level":   "level-1"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V12.2.2": {
				"title":   "External services use publicly trusted certificates"
				"level":   "level-1"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V12.3.1": {
				"title":   "Every inbound and outbound connection uses TLS"
				"level":   "level-2"
				"control": "every-connection-is-encrypted-with-no-plaintext-fallback"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V12.3.2": {
				"title":   "TLS clients validate server certificates"
				"level":   "level-2"
				"control": "no-code-disables-tls-certificate-verification"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V12.3.3": {
				"title":   "Internal HTTP services use transport encryption"
				"level":   "level-2"
				"control": "every-connection-is-encrypted-with-no-plaintext-fallback"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V12.3.4": {
				"title":   "Internal TLS uses trusted certificates"
				"level":   "level-2"
				"control": "every-connection-is-encrypted-with-no-plaintext-fallback"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V12.3.5": {
				"title":   "Internal services authenticate each other strongly"
				"level":   "level-3"
				"control": "internal-services-authenticate-each-other-with-mutual-tls"
			}
			"V13.1.1": {
				"title":   "Documentation lists all communication needs and external services"
				"level":   "level-2"
				"control": "every-external-service-is-registered-with-its-limits-failure-plan-and-exit-route"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.1.2": {
				"title":   "Documentation sets connection limits per service"
				"level":   "level-3"
				"control": "every-external-service-is-registered-with-its-limits-failure-plan-and-exit-route"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.1.3": {
				"title":   "Documentation defines resource management for external services"
				"level":   "level-3"
				"control": "every-external-service-is-registered-with-its-limits-failure-plan-and-exit-route"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.1.4": {
				"title":   "Documentation lists critical secrets and their rotation"
				"level":   "level-3"
				"control": "credentials-rotate"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.2.1": {
				"title":   "Backend-to-backend communication is authenticated and least privileged"
				"level":   "level-2"
				"control": "backend-calls-use-individual-short-lived-identities-and-never-a-default-credential"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.2.2": {
				"title":   "Backend services run with least-privilege credentials"
				"level":   "level-2"
				"control": "each-token-of-the-edge-provider-holds-only-what-its-job-needs"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.2.3": {
				"title":   "No default credentials are used for service authentication"
				"level":   "level-2"
				"control": "backend-calls-use-individual-short-lived-identities-and-never-a-default-credential"
			}
			"V13.2.4": {
				"title":   "An allowlist limits which external systems may be contacted"
				"level":   "level-2"
				"control": "outbound-calls-and-redirects-reach-only-allowlisted-destinations"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.2.5": {
				"title":   "The server may send requests only to allowlisted targets"
				"level":   "level-2"
				"control": "outbound-calls-and-redirects-reach-only-allowlisted-destinations"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.2.6": {
				"title":   "Connections follow their documented configuration"
				"level":   "level-3"
				"control": "every-outbound-call-has-a-timeout-bounded-retries-and-length-limits"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.3.1": {
				"title":   "A secrets manager creates, stores and destroys backend secrets"
				"level":   "level-2"
				"control": "no-secret-in-clear-in-repository"
			}
			"V13.3.2": {
				"title":   "Access to secrets follows least privilege"
				"level":   "level-2"
				"control": "read-and-write-credentials-separated"
			}
			"V13.3.3": {
				"title":   "Cryptographic operations run in an isolated security module"
				"level":   "level-3"
				"control": "keys-live-in-a-managed-key-service-with-a-documented-life-cycle"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.3.4": {
				"title":   "Secrets expire and are rotated as documented"
				"level":   "level-3"
				"control": "credentials-rotate"
				"narrows": {
					"any": [
						{
							"component": "private-monorepo"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.4.1": {
				"title":   "No source control metadata is deployed"
				"level":   "level-1"
				"control": "build-files-not-public"
			}
			"V13.4.2": {
				"title":   "Debug modes are off in production"
				"level":   "level-2"
				"control": "no-component-runs-in-debug-mode-in-production"
			}
			"V13.4.3": {
				"title":   "Directory listings are not exposed"
				"level":   "level-2"
				"control": "folder-served-by-its-index-page"
			}
			"V13.4.4": {
				"title":   "HTTP TRACE is not supported in production"
				"level":   "level-2"
				"control": "only-reading-methods-answered"
			}
			"V13.4.5": {
				"title":   "Internal documentation and monitoring endpoints are not exposed"
				"level":   "level-2"
				"control": "every-administrator-signs-in-with-a-passkey-through-the-single-identity-provider-and-every"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.4.6": {
				"title":   "Detailed backend version information is not exposed"
				"level":   "level-3"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V13.4.7": {
				"title":   "The web tier serves only files with expected extensions"
				"level":   "level-3"
				"control": "a-site-serves-and-deploys-only-allowed-files"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V14.1.1": {
				"title":   "Sensitive data is identified and classified"
				"level":   "level-2"
				"control": "every-asset-and-data-set-is-inventoried-and-classified-with-handling-rules"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "organization"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V14.1.2": {
				"title":   "Each protection level has documented requirements"
				"level":   "level-2"
				"control": "every-asset-and-data-set-is-inventoried-and-classified-with-handling-rules"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V14.2.1": {
				"title":   "Sensitive data goes in the body or headers, never the URL"
				"level":   "level-1"
				"control": "sensitive-data-never-travels-in-a-url"
			}
			"V14.2.2": {
				"title":   "Sensitive data is not cached in server components"
				"level":   "level-2"
				"control": "a-response-with-non-public-data-is-never-cached"
			}
			"V14.2.3": {
				"title":   "Sensitive data is not sent to untrusted parties"
				"level":   "level-2"
				"control": "client-side-assets-are-self-hosted-or-integrity-checked-and-sensitive-data-reaches-only"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V14.2.4": {
				"title":   "Controls for sensitive data are implemented as defined"
				"level":   "level-2"
				"control": "every-asset-and-data-set-is-inventoried-and-classified-with-handling-rules"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V14.2.5": {
				"title":   "Caches store only responses of the expected content type"
				"level":   "level-3"
				"control": "a-response-with-non-public-data-is-never-cached"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V14.2.6": {
				"title":   "Only the minimum sensitive data is returned"
				"level":   "level-3"
				"control": "every-response-returns-only-its-declared-fields"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V14.2.7": {
				"title":   "Sensitive data has a retention class and is deleted on time"
				"level":   "level-3"
				"control": "every-kept-record-and-data-class-has-a-retention-and-a-protected-copy"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "organization"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V14.2.8": {
				"title":   "Sensitive information is removed from uploaded file metadata"
				"level":   "level-3"
				"control": "an-upload-feature-declares-and-enforces-type-size-archive-limits-and-scanning"
				"narrows": {
					"detected": "file-upload"
				}
			}
			"V14.3.1": {
				"title":   "Authenticated data is cleared from the client at session end"
				"level":   "level-1"
				"control": "logout-is-visible-and-clears-authenticated-data-from-the-browser"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V14.3.2": {
				"title":   "Anti-caching headers protect sensitive responses"
				"level":   "level-2"
				"control": "a-response-with-non-public-data-is-never-cached"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V14.3.3": {
				"title":   "Browser storage holds no sensitive data"
				"level":   "level-2"
				"control": "browser-storage-of-our-sites-holds-no-sensitive-data"
			}
			"V15.1.1": {
				"title":   "Documentation sets remediation time frames for vulnerable components"
				"level":   "level-1"
				"control": "known-vulnerabilities-are-patched-within-the-fixed-times"
				"narrows": {
					"any": [
						{
							"component": "organization"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.1.2": {
				"title":   "An inventory of third-party libraries (SBOM) is kept"
				"level":   "level-2"
				"control": "released-artefacts-carry-provenance-and-bill-of-materials"
				"narrows": {
					"any": [
						{
							"component": "private-monorepo"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.1.3": {
				"title":   "Documentation names resource-demanding functions"
				"level":   "level-2"
				"control": "dangerous-functionality-and-components-are-documented-and-isolated"
			}
			"V15.1.4": {
				"title":   "Documentation names risky third-party components"
				"level":   "level-3"
				"control": "third-party-components-are-vetted-at-adoption-and-kept-current"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.1.5": {
				"title":   "Documentation names dangerous functionality"
				"level":   "level-3"
				"control": "dangerous-functionality-and-components-are-documented-and-isolated"
			}
			"V15.2.1": {
				"title":   "No component is past its remediation time frame"
				"level":   "level-1"
				"control": "known-vulnerabilities-are-patched-within-the-fixed-times"
				"narrows": {
					"any": [
						{
							"component": "private-monorepo"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.2.2": {
				"title":   "Defences protect resource-demanding functions from overload"
				"level":   "level-2"
				"control": "every-public-dynamic-endpoint-has-a-request-rate-limit"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.2.3": {
				"title":   "Production holds only the functionality needed"
				"level":   "level-2"
				"control": "a-site-serves-and-deploys-only-allowed-files"
			}
			"V15.2.4": {
				"title":   "Dependencies come from the expected repository"
				"level":   "level-3"
				"control": "every-dependency-pinned"
				"narrows": {
					"any": [
						{
							"component": "private-monorepo"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.2.5": {
				"title":   "Extra protections surround dangerous functionality"
				"level":   "level-3"
				"control": "dangerous-functionality-and-components-are-documented-and-isolated"
			}
			"V15.3.1": {
				"title":   "Only the required fields of a data object are returned"
				"level":   "level-1"
				"control": "every-response-returns-only-its-declared-fields"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.3.2": {
				"title":   "Backend calls do not follow redirects unless intended"
				"level":   "level-2"
				"control": "outbound-calls-and-redirects-reach-only-allowlisted-destinations"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.3.3": {
				"title":   "Mass assignment is prevented"
				"level":   "level-2"
				"control": "every-input-of-a-service-is-validated-against-its-declared-allowlist-schema"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.3.4": {
				"title":   "Proxies pass the original client address correctly"
				"level":   "level-2"
				"control": "no-service-trusts-a-client-settable-header"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.3.5": {
				"title":   "Variables are type-checked with strict comparison"
				"level":   "level-2"
				"control": "code-linted"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.3.6": {
				"title":   "JavaScript is protected against prototype pollution"
				"level":   "level-2"
				"control": "every-input-of-a-service-is-validated-against-its-declared-allowlist-schema"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.3.7": {
				"title":   "HTTP parameter pollution is defended against"
				"level":   "level-2"
				"control": "every-input-of-a-service-is-validated-against-its-declared-allowlist-schema"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V15.4.1": {
				"title":   "Shared objects in threads are accessed safely"
				"level":   "level-3"
				"control": "shared-mutable-state-between-threads-is-forbidden-or-reviewed"
			}
			"V15.4.2": {
				"title":   "Check-then-act on resources is atomic"
				"level":   "level-3"
				"control": "stored-data-changes-are-atomic-and-resources-cannot-be-double-booked"
			}
			"V15.4.3": {
				"title":   "Locks avoid deadlock and livelock"
				"level":   "level-3"
				"control": "shared-mutable-state-between-threads-is-forbidden-or-reviewed"
			}
			"V15.4.4": {
				"title":   "Resource allocation prevents thread starvation"
				"level":   "level-3"
				"control": "shared-mutable-state-between-threads-is-forbidden-or-reviewed"
			}
			"V16.1.1": {
				"title":   "An inventory documents the logging at each layer"
				"level":   "level-2"
				"control": "logging-is-documented-in-one-inventory"
			}
			"V16.2.1": {
				"title":   "Log entries carry when, where, who and what"
				"level":   "level-2"
				"control": "logs-are-structured-correlatable-and-free-of-credentials-and-personal-data"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V16.2.2": {
				"title":   "Log time sources are synchronised and use UTC"
				"level":   "level-2"
				"control": "logs-are-structured-correlatable-and-free-of-credentials-and-personal-data"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V16.2.3": {
				"title":   "Logs go only to documented destinations"
				"level":   "level-2"
				"control": "logging-is-documented-in-one-inventory"
			}
			"V16.2.4": {
				"title":   "Logs are in a format the processor can read and correlate"
				"level":   "level-2"
				"control": "logs-are-structured-correlatable-and-free-of-credentials-and-personal-data"
			}
			"V16.2.5": {
				"title":   "Sensitive data is logged according to its protection level"
				"level":   "level-2"
				"control": "logs-are-structured-correlatable-and-free-of-credentials-and-personal-data"
			}
			"V16.3.1": {
				"title":   "All authentication operations are logged"
				"level":   "level-2"
				"control": "authentication-authorisation-denials-security-events-and-errors-are-logged"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V16.3.2": {
				"title":   "Failed authorisation attempts are logged"
				"level":   "level-2"
				"control": "authentication-authorisation-denials-security-events-and-errors-are-logged"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V16.3.3": {
				"title":   "Defined security events and bypass attempts are logged"
				"level":   "level-2"
				"control": "authentication-authorisation-denials-security-events-and-errors-are-logged"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V16.3.4": {
				"title":   "Unexpected errors and control failures are logged"
				"level":   "level-2"
				"control": "authentication-authorisation-denials-security-events-and-errors-are-logged"
			}
			"V16.4.1": {
				"title":   "Logging encodes data against log injection"
				"level":   "level-2"
				"control": "logs-are-structured-correlatable-and-free-of-credentials-and-personal-data"
			}
			"V16.4.2": {
				"title":   "Logs are protected from access and modification"
				"level":   "level-2"
				"control": "cloud-audit-log-is-kept-four-hundred-days-in-europe"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V16.4.3": {
				"title":   "Logs go to a separate system for analysis and alerting"
				"level":   "level-2"
				"control": "cost-and-status-alerts-become-work-records"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V16.5.1": {
				"title":   "Unexpected errors return a generic message"
				"level":   "level-2"
				"control": "an-unexpected-error-or-failing-dependency-never-leaks-or-grants-access"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V16.5.2": {
				"title":   "The application keeps working safely when an external resource fails"
				"level":   "level-2"
				"control": "an-unexpected-error-or-failing-dependency-never-leaks-or-grants-access"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V16.5.3": {
				"title":   "The application fails safely, never open"
				"level":   "level-2"
				"control": "an-unexpected-error-or-failing-dependency-never-leaks-or-grants-access"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V16.5.4": {
				"title":   "A last-resort handler catches all unhandled exceptions"
				"level":   "level-3"
				"control": "an-unexpected-error-or-failing-dependency-never-leaks-or-grants-access"
				"narrows": {
					"any": [
						{
							"component": "product"
						},
						{
							"component": "worker"
						},
					]
				}
			}
			"V17.1.1": {
				"title":   "The TURN service refuses reserved address ranges"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"detected": "webrtc"
				}
			}
			"V17.1.2": {
				"title":   "The TURN service resists resource exhaustion"
				"level":   "level-3"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"detected": "webrtc"
				}
			}
			"V17.2.1": {
				"title":   "The DTLS certificate key is managed per policy"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"detected": "webrtc"
				}
			}
			"V17.2.2": {
				"title":   "The media server supports approved DTLS suites"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "webrtc"
						},
					]
				}
			}
			"V17.2.3": {
				"title":   "SRTP authentication is checked on the media server"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "webrtc"
						},
					]
				}
			}
			"V17.2.4": {
				"title":   "The media server survives malformed SRTP packets"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "webrtc"
						},
					]
				}
			}
			"V17.2.5": {
				"title":   "The media server survives an SRTP flood"
				"level":   "level-3"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "webrtc"
						},
					]
				}
			}
			"V17.2.6": {
				"title":   "The media server is not open to the DTLS ClientHello race"
				"level":   "level-3"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "webrtc"
						},
					]
				}
			}
			"V17.2.7": {
				"title":   "Recording keeps working under a media flood"
				"level":   "level-3"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "webrtc"
						},
					]
				}
			}
			"V17.2.8": {
				"title":   "The DTLS certificate is checked against the SDP fingerprint"
				"level":   "level-3"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "webrtc"
						},
					]
				}
			}
			"V17.3.1": {
				"title":   "The signalling server survives a flood"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "webrtc"
						},
					]
				}
			}
			"V17.3.2": {
				"title":   "The signalling server survives malformed messages"
				"level":   "level-2"
				"control": "technology-we-do-not-use-is-not-introduced-without-its-requirements"
				"narrows": {
					"all": [
						{
							"component": "product"
						},
						{
							"detected": "webrtc"
						},
					]
				}
			}
		}
	}
}

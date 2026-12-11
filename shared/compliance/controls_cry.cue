// The controls of the Secure Controls Framework domain CRY (ids cited as published, Creative Commons Attribution-NoDerivatives 4.0).
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

controls: {
	"a-product-encrypts-its-data-at-rest-and-in-transit": {
		"title": "Every product we distribute encrypts its data at rest and in transit with state-of-the-art mechanisms, as CRA Annex I requires."
		"scf": [
			"CRY-05",
			"CRY-07",
			"TDA-05",
			"TDA-11.1",
			"TDA-13.1",
		]
		"applies": {
			"all": [
				{
					"any": [
						{
							"component": "product"
						},
						{
							"component": "public-monorepo"
						},
					]
				},
				{
					"fact": "places-products-on-the-eu-market"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "aProductEncryptsItsDataAtRestAndInTransit"
			"todo":        "testssl.sh against product endpoints in the anima release pipeline; storage inspection test; reuses the organization's own encrypted-state practice for the public monorepo. Test: Release-pipeline test: testssl.sh passes and a database file read without the key shows no clear text."
		}
		"params": {}
	}
	"cryptographic-defaults-meet-nist-minimums-through-2030": {
		"title": "Every cryptographic default of ours (TLS minimum version, cipher suites, key lengths) meets NIST minimums through 2030, and weaker settings can be disabled."
		"scf": [
			"CRY-01",
			"CRY-09",
		]
		"applies": {
			"any": [
				{
					"component": "product"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "cryptographicDefaultsMeetNistMinimumsThrough2030"
			"todo":        "Mise task compliance:crypto-defaults in shared/ run by ci.yml: rg over infrastructure/*.tf for min_tls_version and cipher settings; for anima, a release checklist item until anima code exists. Test: Planted test: a Terraform file with min_tls 1.0 makes the task fail; the real tree passes."
		}
		"params": {}
	}
	"every-delivery-channel-resists-a-man-in-the-middle": {
		"title": "Everything we deliver or fetch (pages, packages, tools, checksums) travels over a protected channel and no hash is fetched over an unprotected one."
		"scf": [
			"CRY-03",
			"NET-14",
			"TDA-17",
		]
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "private-monorepo"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyDeliveryChannelResistsAManInTheMiddle"
					"todo":        "Mise task compliance:no-plain-http (rg for http:// in .github, mise-tasks, docs, excluding localhost and XML namespaces, and checksum URLs over http) in both monorepos, plus MDN Observatory test of www in CI. Signed provenance stays with the existing promotion checks. Test: _detects_violation test: a planted http:// download URL fails the task."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyDeliveryChannelResistsAManInTheMiddle"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"every-device-with-company-data-is-disk-encrypted": {
		"title": "Every device that holds company data has full-disk encryption, enforced by the identity provider (Google Workspace)."
		"scf": [
			"CRY-02",
			"CRY-07",
		]
		"applies": {
			"component": "organization"
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "everyDeviceWithCompanyDataIsDiskEncrypted"
			"todo":        "Workspace endpoint management policy requiring encryption; quarterly manual check of the Admin device list, later a scheduled workflow over the device-audit export. Test: Manual: quarterly check that no device in the Admin list shows encryption off; recorded as a dated record."
		}
		"params": {}
	}
	"every-tls-endpoint-offers-forward-secrecy": {
		"title": "Every TLS endpoint of ours (www, status, client sites, later anima) offers forward secrecy."
		"scf": [
			"CRY-03",
			"CRY-05",
		]
		"applies": {
			"any": [
				{
					"component": "client-site"
				},
				{
					"component": "product"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind": "parts"
			"parts": [
				{
					"kind":        "pending"
					"planned":     "test"
					"requirement": "everyTlsEndpointOffersForwardSecrecy"
					"todo":        "Scheduled workflow calling the internet.nl API for www and status (and client sites); fails when the ciphers or key exchange subtest is not green. Anima: checked at each release with the same test. Test: The scheduled run itself: it fails on a non-green subtest and opens or updates one work record (existing failed-scheduled-run requirement)."
				},
				{
					"kind": "client-sites"
					"evidence": {
						"kind":        "pending"
						"planned":     "private"
						"requirement": "everyTlsEndpointOffersForwardSecrecy"
						"todo":        "The client sites' own part, held by each client project's statement of applicability in the private monorepo."
					}
				},
			]
		}
		"params": {}
	}
	"keys-and-nonces-come-from-a-secure-random-source": {
		"title": "Every key and nonce is generated from a cryptographically secure random source."
		"scf": [
			"CRY-01",
			"CRY-09",
		]
		"applies": {
			"any": [
				{
					"component": "product"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "keysAndNoncesComeFromASecureRandomSource"
			"todo":        "Semgrep insecure-random rule in the same CI Semgrep run, plus CodeQL js/insecure-randomness once CodeQL covers services/. Test: _detects_violation test: a planted Math.random() used as a key fails the scan."
		}
		"params": {}
	}
	"no-broken-or-weak-cryptographic-algorithm-is-a-default": {
		"title": "No broken or seriously weak algorithm (MD5, SHA-1, DES, RC4, CBC without MAC) is a default, and any interoperability exception is documented beside the code."
		"scf": [
			"CRY-01",
			"CRY-05",
		]
		"applies": {
			"any": [
				{
					"component": "product"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "test"
			"requirement": "noBrokenOrWeakCryptographicAlgorithmIsADefault"
			"todo":        "Semgrep OSS insecure-hash/cipher rule pack as one CI step in the shared workflow, with a documented-exception comment convention. Test: _detects_violation test: a planted file using sha1 fails the step; a documented exception passes."
		}
		"params": {}
	}
	"secrets-have-a-written-policy-with-rotation": {
		"title": "Secrets have one short written policy for storage (SOPS with Cloud KMS), access and rotation, and each point cites a requirement with a test."
		"scf": [
			"CRY-09",
			"IAC-01",
		]
		"applies": {
			"any": [
				{
					"component": "organization"
				},
				{
					"component": "private-monorepo"
				},
				{
					"component": "public-monorepo"
				},
			]
		}
		"evidence": {
			"kind":        "pending"
			"planned":     "periodic"
			"requirement": "secretsHaveAWrittenPolicyWithRotation"
			"todo":        "One short English policy in shared/ for the ISO 27001 secrets theme, pointing to requirements and tests. Test: Manual yearly review that each policy point cites an existing requirement and test; a check that every cited requirement path exists."
		}
		"params": {}
	}
}

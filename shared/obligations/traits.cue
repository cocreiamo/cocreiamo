// The layers every thing inherits, the traits that bring obligations, and the presets.
package obligations

_wcag: [for id in [
	"1.1.1", "1.2.1", "1.2.2", "1.2.3", "1.2.4", "1.2.5", "1.3.1", "1.3.2", "1.3.3", "1.3.4", "1.3.5",
	"1.4.1", "1.4.2", "1.4.3", "1.4.4", "1.4.5", "1.4.10", "1.4.11", "1.4.12", "1.4.13",
	"2.1.1", "2.1.2", "2.1.4", "2.2.1", "2.2.2", "2.3.1", "2.4.1", "2.4.2", "2.4.3", "2.4.4", "2.4.5",
	"2.4.6", "2.4.7", "2.4.11", "2.5.1", "2.5.2", "2.5.3", "2.5.4", "2.5.7", "2.5.8",
	"3.1.1", "3.1.2", "3.2.1", "3.2.2", "3.2.3", "3.2.4", "3.2.6", "3.3.1", "3.3.2", "3.3.3", "3.3.4",
	"3.3.7", "3.3.8", "4.1.3",
] {item: "wcag-2.2-aa-eaa/WCAG-\(id)", owner: "us"}]

// Layer (a), once for the whole company; layer (b), the platform and the shared services.
layers: [string]: #Profile
layers: {
	organization: {
		title: "The organization"
		plain: "Once for the whole company: an ISO 27001-style management system, GDPR as a processor for clients, NIS2 measures as a voluntary reference and as a supplier to clients in scope, and the CRA duties of a software manufacturer."
		selects: [
			for c in ["4", "5", "6", "7", "8", "9", "10"] {item: "legal/ISO27001-\(c)"},
			for a in ["A.5.1", "A.5.2", "A.5.9", "A.5.15", "A.5.19", "A.5.20", "A.5.21", "A.5.23", "A.5.24", "A.5.26", "A.5.29", "A.5.30", "A.5.34", "A.8.8", "A.8.13", "A.8.15", "A.8.24", "A.8.25", "A.8.28"] {item: "iso-27001-annex-a/\(a)"},
			for g in ["GDPR-28", "GDPR-30", "GDPR-32", "GDPR-33-5", "GDPR-44"] {item: "gdpr/\(g)"},
			{item: "gdpr/GDPR-33-1", params: notify_controller_hours: {value: 24, unit: "hours", stricter: "lower"}},
			for n in ["NIS2-2", "NIS2-20-1", "NIS2-21-2a", "NIS2-21-2b", "NIS2-21-2c", "NIS2-21-2d", "NIS2-21-2e", "NIS2-21-2h", "NIS2-21-2i", "NIS2-21-2j"] {item: "nis2/\(n)"},
			for r in ["CRA-II-5", "CRA-II-6", "CRA-13-6", "CRA-13-8-policy"] {item: "cra/\(r)"},
			{item: "cra/CRA-14-2a", params: early_warning_hours: {value: 24, unit: "hours", stricter: "lower"}},
			{item: "legal/IT-EINV"},
			{item: "legal/IT-RETAIN-10Y", params: retention_years: {value: 10, unit: "years", stricter: "higher"}},
			{item: "legal/AIA-4"},
			{item: "legal/AIA-5"},
		]
	}
	platform: {
		title: "The platform and the shared services"
		plain: "The pipeline, CI, hosting and builds every delivery runs on: signed and traceable builds (SLSA), the OpenSSF Scorecard and Best Practices badge, and the open-source baseline (OSPS)."
		selects: [
			for s in ["SLSA-L1-1", "SLSA-L1-2", "SLSA-L1-3", "SLSA-L2-1", "SLSA-L2-2", "SLSA-L2-3"] {item: "slsa/\(s)"},
			for s in ["SC-Branch-Protection", "SC-Code-Review", "SC-Dangerous-Workflow", "SC-Dependency-Update-Tool", "SC-Pinned-Dependencies", "SC-SAST", "SC-Security-Policy", "SC-Token-Permissions", "SC-Vulnerabilities"] {item: "scorecard/\(s)"},
			for b in ["BP-vulnerability_report_process", "BP-vulnerability_report_private", "BP-test_continuous_integration", "BP-sites_https"] {item: "best-practices-badge/\(b)"},
			for o in ["OSPS-AC-01.01", "OSPS-AC-02.01", "OSPS-BR-01.01", "OSPS-QA-01.01", "OSPS-VM-01.01"] {item: "osps-baseline/\(o)"},
		]
	}
}

// The traits: each brings the obligations of its profile. A trait is a capability or a fact.
traits: [#TraitName]: #Profile
traits: {
	"serves-public-eu": {
		title: "Serves the public in the EU"
		plain: "Anyone in the EU can open it: it must name who runs it, use HTTPS with modern headers, and meet WCAG 2.2 AA."
		selects: [
			{item: "legal/ECD-5", owner: "client"},
			{item: "legal/IT-ECOM-7", owner: "client"},
			for h in ["TLS-https_forced", "TLS-https_hsts", "APPSECPRIV-http_x_frame", "APPSECPRIV-http_referrer_policy", "APPSECPRIV-http_csp", "APPSECPRIV-http_x_content_type", "APPSECPRIV-http_securitytxt"] {item: "internet-nl-and-observatory/INL-WEB-\(h)"},
			for w in _wcag {w},
		]
	}
	"collects-personal-data": {
		title: "Collects personal data"
		plain: "It collects data about people (a form, an account, a log with addresses): a privacy notice, a legal basis for each use, and the client's record of processing."
		selects: [
			{item: "gdpr/GDPR-13", owner: "client"},
			{item: "gdpr/GDPR-6", owner: "client"},
			{item: "gdpr/GDPR-30", owner: "shared"},
			{item: "gdpr/GDPR-25"},
			{item: "gdpr/GDPR-32", owner: "shared"},
			{item: "gdpr/GDPR-5-1e", owner: "client"},
			{item: "gdpr/GDPR-28", owner: "shared"},
		]
	}
	"user-accounts": {
		title: "Has user accounts"
		plain: "People sign in: passwords and sessions done to OWASP ASVS, and people can see, correct and delete their data."
		selects: [
			for v in ["V6.1.1", "V6.2.1", "V6.3.1", "V7.1.1", "V7.2.1", "V8.1.1"] {item: "owasp-asvs/\(v)"},
			for g in ["GDPR-15", "GDPR-16", "GDPR-17", "GDPR-20"] {item: "gdpr/\(g)", owner: "shared"},
		]
	}
	"takes-payments": {
		title: "Takes payments"
		plain: "Money is paid on it: only through a payment provider's own page or form, so card data never reaches us (PCI DSS SAQ A), with the yearly self-assessment."
		selects: [
			{item: "legal/PCI-SAQA-ELIG"},
			{item: "legal/PCI-SAQA-ANNUAL", owner: "client", params: renew_months: {value: 12, unit: "months", stricter: "lower"}},
			{item: "legal/PCI-SAQA-SCRIPTS"},
			{item: "legal/IT-EINV", owner: "client"},
			{item: "legal/IT-RETAIN-10Y", owner: "client", params: retention_years: {value: 10, unit: "years", stricter: "higher"}},
		]
	}
	"sells-to-consumers": {
		title: "Sells to consumers"
		plain: "Private people buy on it: the consumer-law information before the order, a clear 'order and pay' button, a 14-day withdrawal right with an online withdrawal button, VAT One-Stop Shop for other EU countries."
		selects: [
			for c in ["CRD-6", "CRD-8-2", "CRD-8-7", "CRD-11A", "IT-CDC-49", "EU-VAT-OSS"] {item: "legal/\(c)", owner: "shared"},
			{item: "legal/CRD-9", owner: "client", params: withdrawal_days: {value: 14, unit: "days", stricter: "higher"}},
		]
	}
	// The EAA binds the service provider, the client, unless it is a microenterprise (facts.cue).
	"eaa-service-provider": {
		title: "A consumer service under the European Accessibility Act"
		plain: "The client is not a microenterprise and sells to consumers online: the site must meet the accessibility act and publish how it does."
		selects: [
			for e in ["EAA-4-5", "EAA-A1-III-b", "EAA-A1-III-c", "EAA-A1-III-d", "EAA-A1-IV-g1", "EAA-A1-IV-g2", "EAA-13-2", "EAA-13-3"] {item: "wcag-2.2-aa-eaa/\(e)", owner: "shared"},
			{item: "legal/EAA-IT-82", owner: "client"},
		]
	}
	"stores-user-uploads": {
		title: "Stores files uploaded by users"
		plain: "People upload files: they are checked, kept apart from the code, and deleted on request."
		selects: [
			for v in ["V5.1.1", "V5.2.1", "V5.2.2", "V5.3.1", "V5.3.2"] {item: "owasp-asvs/\(v)"},
			{item: "gdpr/GDPR-17", owner: "shared"},
		]
	}
	"uses-cookies-or-analytics": {
		title: "Uses cookies or analytics"
		plain: "It stores or reads something on the visitor's device beyond what is strictly needed: consent first, with a banner that follows the Italian authority's rules."
		selects: [
			{item: "legal/EPRIV-5-3"},
			{item: "legal/IT-CP-122", owner: "client"},
			{item: "legal/GPDP-COOKIE-2021", params: reconsent_months: {value: 6, unit: "months", stricter: "higher"}},
			{item: "gdpr/GDPR-7", owner: "client"},
		]
	}
	"runs-third-party-plugins": {
		title: "Runs third-party plugins"
		plain: "It runs code written by others (WordPress plugins and themes): only vetted sources, updates within a week, daily backups that are tested, and the WordPress hardening guide."
		selects: [
			{item: "legal/OWASP-WP"},
			{item: "wordpress-hardening/WPH-trusted-sources"},
			{item: "wordpress-hardening/WPH-plugin-write-review"},
			{item: "wordpress-hardening/WPH-plugins-updated", params: patch_window_days: {value: 7, unit: "days", stricter: "lower"}},
			{item: "wordpress-hardening/WPH-core-updates", params: patch_window_days: {value: 7, unit: "days", stricter: "lower"}},
			{item: "wordpress-hardening/WPH-backups", params: backup_interval_hours: {value: 24, unit: "hours", stricter: "lower"}},
			{item: "wordpress-hardening/WPH-backup-integrity"},
			{item: "wordpress-hardening/WPH-two-step"},
			{item: "wordpress-hardening/WPH-disallow-file-edit"},
			{item: "wordpress-hardening/WPH-waf", owner: "provider"},
		]
	}
	"distributed-as-software": {
		title: "Distributed as software"
		plain: "We place the software on the market (a product people install or subscribe to): the Cyber Resilience Act duties of a manufacturer, a support period, an SBOM and security updates."
		selects: [
			for r in ["CRA-I-1", "CRA-I-2a", "CRA-I-2b", "CRA-I-2c", "CRA-II-1", "CRA-II-2", "CRA-II-3", "CRA-II-7", "CRA-II-8", "CRA-13-2", "CRA-13-3", "CRA-13-12", "CRA-13-18", "CRA-13-20"] {item: "cra/\(r)"},
			{item: "cra/CRA-13-8-support", params: support_years: {value: 5, unit: "years", stricter: "higher"}},
		]
	}
	"customer-hosted-data": {
		title: "Holds the data of business customers"
		plain: "Business customers put their own data in it: a data processing agreement each, service levels with an error budget, and answers to their security questionnaires."
		selects: [
			{item: "legal/CUST-DPA"},
			{item: "legal/CUST-ASSURANCE"},
			for e in ["EBP-01", "EBP-02", "EBP-03"] {item: "sre-error-budget/\(e)"},
			{item: "gdpr/GDPR-28"},
		]
	}
	"uses-ai": {
		title:   "Uses AI"
		plain:   "It has AI features: people are told when they deal with AI, generated content is marked, and whether it is high-risk is decided and written down."
		selects: [{item: "legal/AIA-50"}, {item: "legal/AIA-6"}]
	}
	"handles-health-data": {
		title: "Handles health data"
		plain: "It processes health data, a special category: an explicit legal condition, an impact assessment before starting, and stricter security."
		selects: [
			{item: "gdpr/GDPR-9", owner: "client"},
			{item: "gdpr/GDPR-35", owner: "client"},
			{item: "gdpr/GDPR-36", owner: "client"},
			{item: "iso-27001-annex-a/A.8.24"},
		]
	}
	// Sector overlays: the client's sector brings NIS2 supply-chain duties and the sector's own rules.
	"sector-health": {
		title: "A client in the health sector"
		plain: "The client is a health organization, usually in scope of NIS2: as its supplier we support its supply-chain security and incident reporting."
		selects: [
			{item: "nis2/NIS2-21-2d", owner: "shared"},
			{item: "nis2/NIS2-21-3", owner: "client"},
			{item: "nis2/NIS2-23-4a", owner: "shared", params: early_warning_hours: {value: 24, unit: "hours", stricter: "lower"}},
		]
	}
	"sector-finance": {
		title: "A client in the finance sector"
		plain: "The client is a bank, insurer or other financial entity: the contract carries the DORA terms for an ICT provider, and we support its incident reporting."
		selects: [
			{item: "legal/DORA-30", owner: "shared"},
			{item: "nis2/NIS2-21-2d", owner: "shared"},
		]
	}
	"sector-public": {
		title: "A client in the public sector"
		plain: "The client is a public body: an accessibility statement in the AgID form, the AgID guidelines, and a qualified cloud for anything we host for it."
		selects: [
			{item: "legal/IT-L4-ACC-DECL", owner: "client"},
			{item: "legal/AGID-ACC-GUIDE"},
			{item: "legal/ACN-CLOUD-QUAL", owner: "shared"},
			{item: "nis2/NIS2-21-2d", owner: "shared"},
		]
	}
	"country-it": {
		title:   "Serves people in Italy"
		plain:   "The Italian law that transposes the EU rules applies: the NIS2 law, the cookie rule, the consumer code."
		selects: [{item: "legal/IT-NIS2-138", owner: "client"}]
	}
	"large-company-client": {
		title:   "A client above the Italian accessibility threshold"
		plain:   "The client is a large company: if its average turnover is above 500 million euros, the Italian accessibility law (L. 4/2004) also binds its site; confirm the turnover with the client."
		selects: [{item: "legal/IT-L4-ACC-DECL", owner: "client"}]
	}
}

// Presets: optional starting sets of traits. A thing adds to or removes from them; they never force or hide.
presets: [string]: [...#TraitName]
presets: {
	"static-site":    ["serves-public-eu"]
	"wordpress-site": ["serves-public-eu", "collects-personal-data", "runs-third-party-plugins", "uses-cookies-or-analytics"]
	"e-commerce":     ["serves-public-eu", "collects-personal-data", "user-accounts", "takes-payments", "sells-to-consumers", "uses-cookies-or-analytics"]
	saas:             ["serves-public-eu", "collects-personal-data", "user-accounts", "distributed-as-software", "customer-hosted-data"]
	"internal-tool":  []
}

// The traits facts bring with them, so a fact cannot be declared without its trait.
derived: {
	"collects-personal-data": "data_categories is not empty"
	"takes-payments":         "payments is true"
	"handles-health-data":    "data_categories holds health"
	"sector-health":          "sector is health"
	"sector-finance":         "sector is finance"
	"sector-public":          "sector is public-sector, or size_class is public-body"
	"country-it":             "countries holds IT"
	"large-company-client":   "size_class is large"
	"eaa-service-provider":   "sells-to-consumers is a trait and size_class is not micro"
}

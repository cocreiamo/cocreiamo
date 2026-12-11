// The regulatory watch: per regulation, its official sources, the layers and traits it feeds and
// the next review. The weekly watch opens a work record when a review falls due or a source changes
// (shared/tools/src/bin/obligations.ts watch). Verified at the source on 2026-12-10 unless said.
package obligations

tracked: [=~"^[a-z0-9-]+$"]: #Tracked

tracked: {
	gdpr: {
		title:       "GDPR, Regulation (EU) 2016/679"
		sources:     [{url: "https://eur-lex.europa.eu/eli/reg/2016/679/oj", what: "the regulation"}]
		feeds:       ["organization", "collects-personal-data", "user-accounts", "handles-health-data", "customer-hosted-data"]
		next_review: "2027-03-10"
		verified:    {on: "2026-12-10", note: "dates read on the Commission's data protection page; EUR-Lex answered a bot challenge and was not read"}
		dates:       [{day: "2018-05-25", what: "applies"}]
	}
	"eprivacy-cookies": {
		title: "ePrivacy art. 5(3), Codice privacy art. 122 and the cookie guidelines of the Italian authority"
		sources: [
			{url: "https://eur-lex.europa.eu/eli/dir/2002/58/oj", what: "the directive"},
			{url: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2003-06-30;196~art122", what: "the Italian article"},
			{url: "https://www.garanteprivacy.it/home/docweb/-/docweb-display/docweb/9677876", what: "the guidelines of 10 June 2021"},
		]
		feeds:       ["uses-cookies-or-analytics"]
		next_review: "2027-01-31"
		verified:    {on: "2026-12-10", note: "art. 122 and the guidelines read; the directive not read (EUR-Lex bot challenge); a Digital Omnibus cookie reform is a proposal, not law"}
		dates:       [{day: "2021-07-09", what: "guidelines published in the Official Gazette"}]
	}
	nis2: {
		title: "NIS2, Directive (EU) 2022/2555 and D.Lgs. 138/2024"
		sources: [
			{url: "https://eur-lex.europa.eu/eli/dir/2022/2555/oj", what: "the directive"},
			{url: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2024-09-04;138", what: "the Italian law"},
			{url: "https://www.acn.gov.it/portale/nis", what: "the national agency's page"},
		]
		feeds:       ["organization", "country-it", "sector-health", "sector-finance", "sector-public"]
		next_review: "2027-01-15"
		verified:    {on: "2026-12-10", note: "Italian law and agency page read; the directive not read (EUR-Lex bot challenge)"}
		dates: [
			{day: "2024-10-16", what: "the Italian law in force"},
			{day: "2027-02-28", what: "end of the yearly registration window on the agency's portal (1 January to 28 February)"},
		]
	}
	cra: {
		title: "Cyber Resilience Act, Regulation (EU) 2024/2847"
		sources: [
			{url: "https://eur-lex.europa.eu/eli/reg/2024/2847/oj", what: "the regulation"},
			{url: "https://digital-strategy.ec.europa.eu/en/policies/cra-summary", what: "the Commission's summary"},
		]
		feeds:       ["organization", "distributed-as-software"]
		next_review: "2027-03-10"
		verified:    {on: "2026-12-10", note: "dates read on the Commission's pages; EUR-Lex not read"}
		dates: [
			{day: "2026-09-11", what: "reporting of actively exploited vulnerabilities applies (art. 14)"},
			{day: "2027-12-11", what: "full application"},
		]
	}
	eaa: {
		title: "European Accessibility Act, Directive (EU) 2019/882 and D.Lgs. 82/2022"
		sources: [
			{url: "https://eur-lex.europa.eu/eli/dir/2019/882/oj", what: "the directive"},
			{url: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2022-05-27;82", what: "the Italian law"},
		]
		feeds:       ["eaa-service-provider", "serves-public-eu"]
		next_review: "2027-02-15"
		verified:    {on: "2026-12-10", note: "art. 1 of the Italian law read; the microenterprise exemption (under 10 staff and at most 2 million euros) and the AgID guidelines of 4 March 2026 come from AGCOM and AgID snippets, not read in full"}
		dates:       [{day: "2025-06-28", what: "applies to services placed on the market"}]
	}
	"ai-act": {
		title: "AI Act, Regulation (EU) 2024/1689, as amended by Regulation (EU) 2026/1744"
		sources: [
			{url: "https://eur-lex.europa.eu/eli/reg/2024/1689/oj", what: "the regulation"},
			{url: "https://digital-strategy.ec.europa.eu/en/policies/regulatory-framework-ai", what: "the Commission's page"},
		]
		feeds:       ["organization", "uses-ai"]
		next_review: "2027-01-15"
		verified:    {on: "2026-12-10", note: "the omnibus and its dates read on the Commission's page; the new wording of art. 4 from secondary sources"}
		dates: [
			{day: "2025-02-02", what: "prohibitions and AI literacy (art. 4)"},
			{day: "2026-08-02", what: "general application and most of art. 50"},
			{day: "2026-12-02", what: "marking of generated content (art. 50(2)) for systems already on the market"},
			{day: "2027-12-02", what: "high-risk systems of Annex III"},
		]
	}
	"consumer-law": {
		title: "Consumer Rights Directive 2011/83/EU, Directive (EU) 2023/2673 and the Italian consumer code"
		sources: [
			{url: "https://eur-lex.europa.eu/eli/dir/2011/83/oj", what: "the directive"},
			{url: "https://eur-lex.europa.eu/eli/dir/2023/2673/oj", what: "the withdrawal function"},
			{url: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2005-09-06;206~art52", what: "the Italian article on withdrawal"},
		]
		feeds:       ["sells-to-consumers"]
		next_review: "2027-01-31"
		verified:    {on: "2026-12-10", note: "art. 52 of the Italian code read; the date of the withdrawal function from the Commission's page; its Italian transposition not found"}
		dates:       [{day: "2026-06-19", what: "the online withdrawal function applies"}]
	}
	"e-commerce": {
		title:       "E-commerce Directive 2000/31/EC and D.Lgs. 70/2003"
		sources:     [{url: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2003-04-09;70~art7", what: "the Italian article on information"}]
		feeds:       ["serves-public-eu"]
		next_review: "2027-06-10"
		verified:    {on: "2026-12-10", note: "art. 7 read"}
		dates:       []
	}
	"it-invoicing": {
		title: "Italian electronic invoicing and record keeping"
		sources: [
			{url: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2015-08-05;127", what: "the e-invoicing law, art. 1 repealed from 2027"},
			{url: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:regio.decreto:1942-03-16;262~art2220", what: "the civil code on keeping records"},
		]
		feeds:       ["organization", "takes-payments"]
		next_review: "2026-12-31"
		verified:    {on: "2026-12-10", note: "the repeals by D.Lgs. 10/2026 and D.Lgs. 141/2026 read; the new article numbers from press only; art. 2220 not read"}
		dates:       [{day: "2027-01-01", what: "the VAT and tax consolidated acts apply; the legal basis of e-invoicing and record keeping moves"}]
	}
	"pci-dss": {
		title:       "PCI DSS v4.0.1 and SAQ A"
		sources:     [{url: "https://blog.pcisecuritystandards.org/important-updates-announced-for-merchants-validating-to-self-assessment-questionnaire-a", what: "the change of SAQ A"}]
		feeds:       ["takes-payments"]
		next_review: "2027-03-31"
		verified:    {on: "2026-12-10", note: "read: SAQ A drops 6.4.3, 11.6.1 and 12.3.1 and adds the criterion that the site is not susceptible to script attacks"}
		dates:       [{day: "2025-03-31", what: "the January 2025 SAQ A applies"}]
	}
	"wcag-en301549": {
		title: "WCAG 2.2 and EN 301 549"
		sources: [
			{url: "https://www.w3.org/TR/WCAG22/", what: "the recommendation"},
			{url: "https://www.etsi.org/deliver/etsi_en/301500_301599/301549/", what: "the European standard"},
		]
		feeds:       ["serves-public-eu", "eaa-service-provider"]
		next_review: "2027-06-10"
		verified:    {on: "2026-12-10", note: "WCAG 2.2 of 12 December 2024 and EN 301 549 V4.1.1 read; whether V4.1.1 is harmonised not checked"}
		dates:       []
	}
	dora: {
		title:       "DORA, Regulation (EU) 2022/2554"
		sources:     [{url: "https://www.eiopa.europa.eu/digital-operational-resilience-act-dora_en", what: "the supervisor's page"}]
		feeds:       ["sector-finance"]
		next_review: "2027-06-10"
		verified:    {on: "2026-12-10", note: "date read on the EIOPA page; EUR-Lex not read"}
		dates:       [{day: "2025-01-17", what: "applies"}]
	}
	"owasp-asvs": {
		title:       "OWASP ASVS 5.0.0"
		sources:     [{url: "https://asvs.owasp.org/", what: "the standard"}]
		feeds:       ["user-accounts", "stores-user-uploads"]
		next_review: "2027-06-10"
		verified:    {on: "2026-12-10", note: "version 5.0.0 of 30 May 2025 read"}
		dates:       []
	}
	wordpress: {
		title:       "Hardening WordPress (WordPress.org); OWASP publishes no WordPress guide"
		sources:     [{url: "https://developer.wordpress.org/advanced-administration/security/hardening/", what: "the guide"}]
		feeds:       ["runs-third-party-plugins"]
		next_review: "2027-03-10"
		verified:    {on: "2026-12-10", note: "read, updated 14 October 2026"}
		dates:       []
	}
	"iso-27001": {
		title:       "ISO/IEC 27001:2022 and Amendment 1:2024"
		sources:     [{url: "https://www.iso.org/standard/27001", what: "the standard"}]
		feeds:       ["organization"]
		next_review: "2027-06-10"
		verified:    {on: "no", reason: "iso.org refused the request (403); the amendment date of 23 February 2024 comes from IEC and a national standards body"}
		dates:       []
	}
	"it-accessibility-law": {
		title: "Italian accessibility law, L. 4/2004, and the AgID guidelines"
		sources: [
			{url: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:legge:2004-01-09;4~art3", what: "the law, art. 3"},
			{url: "https://www.agid.gov.it/it/design-servizi/accessibilita", what: "AgID's page"},
		]
		feeds:       ["sector-public", "large-company-client"]
		next_review: "2027-01-15"
		verified:    {on: "no", reason: "the 500 million threshold was read in the law; whether private companies above it must still publish the statement after D.Lgs. 82/2022 could not be read (agid.gov.it refused, 403)"}
		dates:       []
	}
	"supply-chain-frameworks": {
		title: "SLSA, OpenSSF Scorecard, Best Practices badge, OSPS Baseline"
		sources: [
			{url: "https://slsa.dev/spec/", what: "SLSA"},
			{url: "https://github.com/ossf/scorecard/blob/main/docs/checks.md", what: "Scorecard checks"},
			{url: "https://www.bestpractices.dev/en/criteria", what: "the badge criteria"},
			{url: "https://baseline.openssf.org/", what: "OSPS Baseline"},
		]
		feeds:       ["platform"]
		next_review: "2027-03-10"
		verified:    {on: "no", reason: "not re-read in this round; the checklists of shared/compliance were read on 2026-12-09"}
		dates:       []
	}
}

tracked: "it-ai-law": {
	title:       "Italian AI law, L. 132/2025"
	sources:     [{url: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:legge:2025-09-23;132", what: "the law"}]
	feeds:       ["uses-ai"]
	next_review: "2027-01-15"
	verified:    {on: "no", reason: "only its entry into force on 2025-10-10 was read on Normattiva; its obligations for a provider of an AI feature were not read, and the URN date is taken from the law's number, not read"}
	dates:       [{day: "2025-10-10", what: "in force"}]
}

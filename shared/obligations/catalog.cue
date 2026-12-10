// The catalog of the obligations that no checklist of shared/compliance holds yet: the law
// of the web, of selling online and of invoicing, the clauses of the ISO 27001 management system and
// what customers and sector clients ask of a supplier. Items keep the numbering of their source.
// When the control engine adopts OSCAL catalogs, this one becomes one of them.
package obligations

#Item: {
	title:  string & !=""
	source: =~"^https://"
}

legal: [=~"^[A-Z][A-Z0-9.-]*$"]: #Item

legal: {
	// ePrivacy and the Italian cookie rules.
	"EPRIV-5-3":        {title: "Storing or reading information on a visitor's device needs prior consent, unless strictly necessary for the service asked", source: "https://eur-lex.europa.eu/eli/dir/2002/58/oj"}
	"IT-CP-122":        {title: "The Italian rule on cookies (Codice privacy, art. 122) is followed as the transposition of ePrivacy art. 5(3)", source: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2003-06-30;196"}
	"GPDP-COOKIE-2021": {title: "The cookie banner follows the Italian authority's guidelines of 10 June 2021: closing it refuses, no scrolling as consent, no new request before six months", source: "https://www.garanteprivacy.it/home/docweb/-/docweb-display/docweb/9677876"}

	// Selling at a distance to consumers.
	"CRD-6":     {title: "Before an order, the consumer gets the pre-contractual information: trader, price with taxes, delivery, withdrawal right", source: "https://eur-lex.europa.eu/eli/dir/2011/83/oj"}
	"CRD-8-2":   {title: "The order button says that ordering means paying", source: "https://eur-lex.europa.eu/eli/dir/2011/83/oj"}
	"CRD-8-7":   {title: "The contract is confirmed on a durable medium", source: "https://eur-lex.europa.eu/eli/dir/2011/83/oj"}
	"CRD-9":     {title: "The consumer can withdraw within 14 days without a reason, with the model form offered", source: "https://eur-lex.europa.eu/eli/dir/2011/83/oj"}
	"CRD-11A":   {title: "The online interface offers a withdrawal function, a button to withdraw from a distance contract (Directive (EU) 2023/2673, from 19 June 2026)", source: "https://eur-lex.europa.eu/eli/dir/2023/2673/oj"}
	"IT-CDC-49": {title: "The Italian consumer code (art. 49 and following) is followed for distance contracts", source: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2005-09-06;206"}
	"ECD-5":     {title: "The site names the provider: name, address, e-mail, VAT number and register", source: "https://eur-lex.europa.eu/eli/dir/2000/31/oj"}
	"IT-ECOM-7": {title: "The Italian e-commerce decree (D.Lgs. 70/2003, art. 7) information is on the site", source: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2003-04-09;70"}

	// Payments through a provider, keeping the card scope minimal.
	"PCI-SAQA-ELIG":    {title: "Card data never touches our systems: payment by the provider's redirect or embedded form only, which keeps the merchant eligible for SAQ A", source: "https://www.pcisecuritystandards.org/document_library/"}
	"PCI-SAQA-ANNUAL":  {title: "The merchant's SAQ A and the provider's attestation of compliance are filed and renewed every year", source: "https://www.pcisecuritystandards.org/document_library/"}
	"PCI-SAQA-SCRIPTS": {title: "The pages that lead to payment are protected against script injection that could change the payment form", source: "https://www.pcisecuritystandards.org/document_library/"}

	// Invoicing and tax records (Italy).
	"IT-EINV":       {title: "Invoices are issued electronically through the exchange system of the revenue agency (SdI); the legal basis moves to the VAT consolidated act from 1 January 2027", source: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2015-08-05;127"}
	"IT-RETAIN-10Y": {title: "Invoices and accounting records are kept ten years", source: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:regio.decreto:1942-03-16;262~art2220"}
	"EU-VAT-OSS":    {title: "Sales to consumers in other EU countries above the yearly threshold are declared through the One-Stop Shop", source: "https://vat-one-stop-shop.ec.europa.eu/index_en"}

	// AI Act.
	"AIA-4":  {title: "Measures support enough AI literacy of those who operate AI systems for us (art. 4 as amended by Regulation (EU) 2026/1744)", source: "https://eur-lex.europa.eu/eli/reg/2024/1689/oj"}
	"AIA-5":  {title: "No prohibited AI practice is used", source: "https://eur-lex.europa.eu/eli/reg/2024/1689/oj"}
	"AIA-6":  {title: "Whether an AI system is high-risk is decided and recorded", source: "https://eur-lex.europa.eu/eli/reg/2024/1689/oj"}
	"AIA-50": {title: "People are told when they interact with an AI system, and generated content is marked", source: "https://eur-lex.europa.eu/eli/reg/2024/1689/oj"}

	// The ISO/IEC 27001 management system (clauses 4 to 10, titles only).
	"ISO27001-4":  {title: "Context of the organization and scope of the management system", source: "https://www.iso.org/standard/27001"}
	"ISO27001-5":  {title: "Leadership and the information security policy", source: "https://www.iso.org/standard/27001"}
	"ISO27001-6":  {title: "Risk assessment, risk treatment and the statement of applicability", source: "https://www.iso.org/standard/27001"}
	"ISO27001-7":  {title: "Support: resources, competence, awareness, communication, documented information", source: "https://www.iso.org/standard/27001"}
	"ISO27001-8":  {title: "Operation: the risk treatment is carried out", source: "https://www.iso.org/standard/27001"}
	"ISO27001-9":  {title: "Monitoring, internal audit and management review", source: "https://www.iso.org/standard/27001"}
	"ISO27001-10": {title: "Nonconformity, corrective action and continual improvement", source: "https://www.iso.org/standard/27001"}

	// What customers and sector clients ask of a supplier.
	"CUST-ASSURANCE": {title: "A customer's security questionnaire (SOC 2 or ISO 27001 style) is answered from the statement of applicability and the evidence", source: "https://www.iso.org/standard/27001"}
	"CUST-DPA":       {title: "Each customer has a data processing agreement that meets GDPR art. 28, with the list of sub-processors", source: "https://eur-lex.europa.eu/eli/reg/2016/679/oj"}
	"DORA-30":        {title: "A contract with a financial client carries the terms DORA art. 30 requires of an ICT provider: service levels, audit, incident help, exit", source: "https://eur-lex.europa.eu/eli/reg/2022/2554/oj"}
	"IT-L4-ACC-DECL": {title: "A public body's site, or the site of a company above the legal turnover threshold, publishes an accessibility statement in the AgID form", source: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:legge:2004-01-09;4"}
	"AGID-ACC-GUIDE": {title: "The site follows the AgID guidelines on the accessibility of IT tools", source: "https://www.agid.gov.it/it/design-servizi/accessibilita"}
	"ACN-CLOUD-QUAL": {title: "A cloud service sold to a public body is qualified by the national cybersecurity agency", source: "https://www.acn.gov.it/portale/cloud"}
	"IT-NIS2-138":    {title: "The Italian NIS2 law (D.Lgs. 138/2024) obligations of a client in scope are supported by us as its supplier", source: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2024-09-04;138"}
	"EAA-IT-82":      {title: "The Italian transposition of the European Accessibility Act (D.Lgs. 82/2022) applies to the service", source: "https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2022-05-27;82"}
	"OWASP-WP":       {title: "The WordPress site follows the hardening guidance of WordPress.org", source: "https://developer.wordpress.org/advanced-administration/security/hardening/"}
}

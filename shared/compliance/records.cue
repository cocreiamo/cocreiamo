// The attestations, the providers, the private records and the weakenings
// (shared/skills/keeping-compliance/SKILL.md). An attestation, an exception and a weakening are made
// only from the founder's words; a provider record only from the provider's own page, read on the day
// its review counts from.
package compliance

attestations: {}

providers: {
	"github": {
		name:            "GitHub"
		standard:        "ISO/IEC 27001"
		certificate_url: "https://docs.github.com/en/organizations/keeping-your-organization-secure/managing-security-settings-for-your-organization/accessing-compliance-reports-for-your-organization"
		theirs:          "The information security management system of GitHub.com, GitHub Actions and Packages, certified ISO/IEC 27001:2022 (the page lists the certificate, read 2026-12-10; the certificate itself is read in the organization settings): the buildings, hardware, power and network that run the repositories and the hosted runners."
		ours:            "The settings of the organization and its repositories, the rulesets, the workflows and their permissions, the identities and tokens we create."
		review_by:       "2027-12-10"
	}
	"cloudflare": {
		name:            "Cloudflare"
		standard:        "ISO/IEC 27001"
		certificate_url: "https://www.cloudflare.com/trust-hub/compliance-resources/iso-certifications/"
		theirs:          "The global cloud platform and its offices, in the scope of its ISO/IEC 27001:2022 certificate (read 2026-12-10; its SOC 2 Type II report covers every plan): the facilities, hardware and network that run the Workers, D1, R2, DNS and Access."
		ours:            "The configuration of our zones, Workers, databases, buckets and Access policies, and the tokens of the account."
		review_by:       "2027-12-10"
	}
	"google-cloud": {
		name:            "Google Cloud"
		standard:        "ISO/IEC 27001"
		certificate_url: "https://cloud.google.com/security/compliance/iso-27001"
		theirs:          "The information security management system of the Google Cloud services and Google Workspace, certified ISO/IEC 27001:2022 (read 2026-12-10): the data centres, hardware and network that run the storage, the key service, the logs and the mail."
		ours:            "The projects, buckets, keys, service accounts and their roles, the Workspace settings and the devices that sign in."
		review_by:       "2027-12-10"
	}
	"hostinger": {
		name:            "Hostinger"
		standard:        "ISO/IEC 27001"
		certificate_url: "https://trust.hostinger.com/"
		theirs:          "The hosting operated by the certified legal entity, ISO/IEC 27001:2022 (read 2026-12-10); the page names no scope, so which data centres and services the certificate covers is not stated and is to be read on the certificate."
		ours:            "The sites of the clients we host there: their software, their accounts, their files and their backups."
		review_by:       "2027-12-10"
	}
}

private_records: {}
weakenings:      {}
exceptions:      {}

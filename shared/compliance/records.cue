// The attestations, the providers, the private records and the weakenings
// (shared/skills/keeping-compliance/SKILL.md). An attestation, an exception and a weakening are made
// only from the founder's words; a provider record only from the provider's own page, read on the day
// its review counts from.
package compliance

// The founder's answers of 2026-12-10 (architecture/decisions/2026-12-10-client-sites-never-count-against-the-organization.md).
attestations: {
	"no-premises-beyond-the-work-devices": {
		role:        "founder"
		what:        "No office, server or NAS holds the systems or the data: everything runs at GitHub, Cloudflare, Google Cloud and Hostinger, and the only device at home is the work computer."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"work-devices-are-encrypted-locked-and-updated": {
		role:        "founder"
		what:        "The work computer, and the phone where it is used for work, has an encrypted disk, locks by itself and updates by itself."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"a-retired-device-is-wiped": {
		role:        "founder"
		what:        "A work device is wiped completely before it is retired."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"every-console-of-ours-asks-a-second-factor": {
		role:        "founder"
		what:        "Google Workspace, GitHub, Cloudflare and Hostinger are always entered with a second factor (a passkey or an app)."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"access-was-reviewed-within-three-months": {
		role:        "founder"
		what:        "Within the last three months who has access to what was reviewed and what is not needed was removed."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-03-10"
	}
	"the-providers-dpas-are-accepted": {
		role:        "founder"
		what:        "The data processing agreements of Google, Cloudflare, GitHub and Hostinger are accepted."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"each-client-site-has-a-processing-contract": {
		role:        "founder"
		what:        "With every client that has a site a contract states who is the controller of the data and who the processor."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"a-record-of-processing-is-kept": {
		role:        "founder"
		what:        "A current record of processing is kept, even as one document, for the organization and for every client."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"no-data-protection-officer-is-needed-this-year": {
		role:        "founder"
		what:        "The need for a data protection officer was assessed: none is needed, written for this year."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"the-security-policies-and-risks-are-approved": {
		role:        "founder"
		what:        "The security policies and the list of risks, as they are in the monorepo, are approved for a year."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"security-training-within-three-months": {
		role:        "founder"
		what:        "Security training was done within the last three months."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-03-10"
	}
	"the-continuity-plan-is-written": {
		role:        "founder"
		what:        "A written plan makes the project go on within a week without the founder: who has the keys and where the recovery codes are."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"the-vision-and-principles-were-reread-in-2026": {
		role:        "founder"
		what:        "The vision and the principles were reread in 2026."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"the-invoices-are-reconciled-every-month": {
		role:        "founder"
		what:        "Every month the invoices are compared with the declared services."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"every-paid-service-has-a-cap-at-its-provider": {
		role:        "founder"
		what:        "Every paid service has a monthly spending cap set at its provider."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"client-site-files-travel-only-over-sftp-or-ssh": {
		role:        "founder"
		what:        "The files of the client sites travel only over SFTP or SSH, never plain FTP."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
	"client-site-plugins-come-from-trusted-sources": {
		role:        "founder"
		what:        "Only plugins from the official WordPress directory or from vendors that were assessed are installed on the client sites."
		date:        "2026-12-10"
		words:       "«si tutto»"
		valid_until: "2027-12-10"
	}
}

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

// The things of the public monorepo and the traits each declares. Client projects declare theirs in
// the private monorepo, by codename, against the same schema (#Thing); none is named here.
package obligations

things: [=~"^[a-z][a-z0-9-]*$"]: #Thing

_ourSite: {
	kind:    "own-site"
	preset:  "static-site"
	facts:   {countries: ["IT", "EU-other"], payments: false, size_class: "ours", sector: "none"}
	removes: []
	owners:  {}
	responsibility: {
		controller:    "us"
		processor:     "none"
		providers:     ["Cloudflare", "GitHub"]
		client_owns:   []
		we_own:        ["the content", "the privacy and cookie notices", "the security headers", "accessibility"]
		providers_own: ["the edge network and its physical security (Cloudflare)", "the source hosting and the runners (GitHub)"]
	}
}

things: {
	// The public site: a static site with a cookie preference page and analytics consent.
	"cocreiamo-www": _ourSite & {
		facts: data_categories: ["usage"]
		traits: ["uses-cookies-or-analytics"]
	}
	"anima-roadmap": _ourSite & {
		facts: data_categories: []
		traits: []
	}
	// The product: a SaaS that business customers fill with their own data, with AI features.
	anima: {
		kind:   "product"
		preset: "saas"
		facts: {
			countries:       ["IT", "EU-other"]
			data_categories: ["identity", "contact", "account", "usage", "user-content"]
			payments:        false
			size_class:      "ours"
			sector:          "none"
		}
		traits:  ["uses-ai", "stores-user-uploads"]
		removes: []
		owners:  {}
		responsibility: {
			controller:    "us"
			processor:     "us"
			providers:     ["Hetzner", "Cloudflare", "Google", "GitHub"]
			client_owns:   ["the lawful basis of the data each customer puts in", "its users and their access"]
			we_own:        ["the product's security", "the data processing agreement", "the support period and updates", "the service levels"]
			providers_own: ["the data centres and hardware (Hetzner)", "the edge network (Cloudflare)", "the cloud identity and storage (Google)"]
		}
	}
}

package inhouse

inHouse: "services/backstage/src/index.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "The Worker that fronts the container of Backstage: it refuses a request without the Cloudflare Access token and starts the container with the secrets it reads by name"
	reason:     "Cloudflare's own Containers library does the work (getContainer); what is written here is the refusal and the list of names the container receives, about thirty lines"
	alternatives: [
		{name: "Cloudflare Containers library", url: "https://developers.cloudflare.com/containers/", read: "2026-12-12"},
		{name: "Cloudflare Access alone, no Worker check", url: "https://developers.cloudflare.com/cloudflare-one/applications/configure-apps/self-hosted-public-app/", read: "2026-12-12"},
	]
}

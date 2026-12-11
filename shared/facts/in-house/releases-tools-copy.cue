package inhouse

inHouse: "releases/tools/src/bin/copy.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "The gate between a tested image and a public package: copies by digest and never moves an existing tag"
	reason:     "skopeo copies, but neither crane (go-containerregistry) nor oras has a mode that refuses to move a tag; the gate is about 120 lines over skopeo"
	alternatives: [
		{name: "skopeo", url: "https://github.com/containers/skopeo", read: "2026-12-10"},
		{name: "go-containerregistry (crane)", url: "https://github.com/google/go-containerregistry", read: "2026-12-10"},
		{name: "oras", url: "https://oras.land/docs/", read: "2026-12-10"},
	]
}

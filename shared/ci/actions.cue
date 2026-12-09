// The actions the workflows of the organization use, each pinned to a commit with the version the
// commit is. A workflow takes its action from here (`ci.actions.checkout.uses`), so a pin is changed
// in one place and an unpinned action cannot be written. The generator adds the version as the
// comment that the update bot reads, beside every `uses:` it writes.
package ci

#Action: {
	uses:    =~"^[A-Za-z0-9_./-]+@[0-9a-f]{40}$"
	version: =~"^v[0-9]+\\.[0-9]+\\.[0-9]+$"
}

actions: [string]: #Action
actions: {
	hardenRunner:     {uses: "step-security/harden-runner@a0aec960f8e7f7f2a0335a089fb53d28a4bedeab", version: "v2.24.0"}
	checkout:         {uses: "actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1", version: "v7.0.1"}
	setupNode:        {uses: "actions/setup-node@949feb2413d6458794dcd2491c4babbbce0c15c1", version: "v7.1.0"}
	uploadArtifact:   {uses: "actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9", version: "v7.0.2"}
	downloadArtifact: {uses: "actions/download-artifact@9000827ccba6bdab643e8b6fd33ac0654aef8333", version: "v8.0.2"}
	miseAction:       {uses: "jdx/mise-action@3277a0f272901982804abc53abd93520db809be4", version: "v5.4.0"}
	gateOfJobs:       {uses: "re-actors/alls-green@b5b5b37504aa4183270bd3d855c52a67f212be35", version: "v1.3.0"}
}

// What the generator writes as the comment of each pin: `uses: <pin>` is followed by `# <version>`.
pins: {for _, a in actions {(a.uses): a.version}}
